#!/usr/bin/env python3
# Modo QUIOSQUE dos jogos Lazer & Sport (Godot 3.6): prepara o APK exportado.
#
# NAO e uma segunda versao do jogo. E um APK so: o mesmo jogo, com a opcao QUIOSQUE
# ligada ou desligada nas configuracoes do operador. Este passo so coloca no APK a peca
# Android que faz essa opcao funcionar (sem ela, a opcao QUIOSQUE nao tem efeito).
#
# Uso:
#   python3 quiosque/apk_quiosque.py JOGO_exportado.apk JOGO.apk [opcoes]
# Opcoes:
#   --build-tools PASTA  build-tools do Android SDK (d8, zipalign, apksigner). Sem ela, usa
#                        ANDROID_BUILD_TOOLS ou a versao mais nova em ANDROID_HOME / ANDROID_SDK_ROOT.
#   --ks ARQUIVO --alias NOME
#                        assina com a sua chave. Senhas pelas variaveis de ambiente
#                        QUIOSQUE_KS_PASS e QUIOSQUE_KEY_PASS (se faltar a segunda, usa a primeira).
#                        Sem --ks: chave de DEPURACAO do SDK (~/.android/debug.keystore).
#   --sem-assinar        so alinha (zipalign) e nao assina: para quem assina depois, com o proprio passo.
#
# O que faz (nada alem disto):
#   1) AndroidManifest.xml (binario):
#      - categoria LEANBACK_LAUNCHER na atividade do jogo (icone no inicio das caixas Android TV);
#      - meta-data org.godotengine.plugin.v1.LazerQuiosque = br.com.lazersport.kids.Quiosque;
#      - atividade br.com.lazersport.kids.Inicio (tema NoDisplay, MAIN + HOME + DEFAULT).
#   2) junta o classes.dex do Godot com o quiosque/classes.dex (d8 --release --min-api 19, um dex so).
#   3) tira a assinatura antiga, zipalign -p 4 e assina de novo (mexer no APK invalida a assinatura).
# A assinatura precisa ser sempre a MESMA chave: a TV box nao instala por cima com outra chave.
import argparse, glob, os, shutil, struct, subprocess, sys, tempfile, zipfile

AQUI = os.path.dirname(os.path.abspath(__file__))
PLUGIN_DEX = os.path.join(AQUI, 'classes.dex')
BT = ''


def u16(b, o):
    return struct.unpack_from('<H', b, o)[0]


def u32(b, o):
    return struct.unpack_from('<I', b, o)[0]


def read_pool(b, o):
    hs, size = u16(b, o + 2), u32(b, o + 4)
    cnt, scnt, flags, sstart, ststart = struct.unpack_from('<IIIII', b, o + 8)
    utf8 = bool(flags & 0x100)
    offs = [u32(b, o + hs + 4 * i) for i in range(cnt)]
    strs = []
    for so in offs:
        p = o + sstart + so
        if utf8:
            n = b[p]; p += 1
            if n & 0x80:
                p += 1
            bl = b[p]; p += 1
            if bl & 0x80:
                bl = ((bl & 0x7F) << 8) | b[p]; p += 1
            strs.append(b[p:p + bl].decode('utf-8'))
        else:
            n = u16(b, p); p += 2
            if n & 0x8000:
                n = ((n & 0x7FFF) << 16) | u16(b, p); p += 2
            strs.append(b[p:p + 2 * n].decode('utf-16le'))
    return dict(off=o, size=size, hs=hs, cnt=cnt, scnt=scnt, flags=flags, sstart=sstart, ststart=ststart, utf8=utf8, strs=strs)


def enc(s, utf8):
    if utf8:
        bb = s.encode('utf-8')
        assert len(s) < 128 and len(bb) < 128
        return bytes([len(s), len(bb)]) + bb + b'\0'
    return struct.pack('<H', len(s)) + s.encode('utf-16le') + b'\0\0'


def build_pool(P, extra):
    assert P['scnt'] == 0, 'string pool com estilos: nao suportado'
    strs = P['strs'] + extra
    data = b''
    offs = []
    for s in strs:
        offs.append(len(data))
        data += enc(s, P['utf8'])
    while len(data) % 4:
        data += b'\0'
    hs = 28
    sstart = hs + 4 * len(strs)
    size = sstart + len(data)
    head = struct.pack('<HHIIIIII', 0x0001, hs, size, len(strs), 0, P['flags'], sstart, 0)
    return head + b''.join(struct.pack('<I', x) for x in offs) + data


INICIO = 'br.com.lazersport.kids.Inicio'
META_N = 'org.godotengine.plugin.v1.LazerQuiosque'
META_V = 'br.com.lazersport.kids.Quiosque'
HOME = 'android.intent.category.HOME'
DEFAULT = 'android.intent.category.DEFAULT'
LEANBACK = 'android.intent.category.LEANBACK_LAUNCHER'
THEME_NODISPLAY = 0x01030055      # @android:style/Theme.NoDisplay


def chunks(rest):
    out = []
    o = 0
    while o < len(rest):
        t, sz = u16(rest, o), u32(rest, o + 4)
        out.append(bytearray(rest[o:o + sz]))
        o += sz
    return out


def el_name(c, strs):
    return strs[u32(c, 20)]


def attrs(c):
    n = u16(c, 28)
    return [bytearray(c[36 + 20 * i:36 + 20 * (i + 1)]) for i in range(n)]


def attr_name(a, strs):
    return strs[u32(a, 4)]


def attr_str(a, strs):
    raw = u32(a, 8)
    return strs[raw] if raw != 0xFFFFFFFF else None


def make_start(tmpl, alist):
    c = bytearray(tmpl[:36])
    struct.pack_into('<I', c, 4, 36 + 20 * len(alist))
    struct.pack_into('<H', c, 28, len(alist))
    struct.pack_into('<HHH', c, 30, 0, 0, 0)      # sem id/class/style
    for a in alist:
        c += a
    return c


def set_str(a, idx):
    struct.pack_into('<I', a, 8, idx)
    struct.pack_into('<I', a, 16, idx)
    assert a[15] == 0x03


def patch_manifest(b):
    assert u16(b, 0) == 0x0003
    P = read_pool(b, 8)
    strs = P['strs']
    want = [INICIO, META_N, META_V, HOME, DEFAULT, LEANBACK]
    extra = [s for s in want if s not in strs]
    allstr = strs + extra
    idx = {s: i for i, s in enumerate(allstr)}
    pool = build_pool(P, extra)
    rest = b[8 + P['size']:]
    C = chunks(rest)
    S_ = allstr
    # acha as pecas que vamos copiar
    meta_i = phoenix_i = None
    godot_i = None
    for i, c in enumerate(C):
        if u16(c, 0) != 0x0102:
            continue
        nm = el_name(c, S_)
        al = attrs(c)
        names = {attr_name(a, S_): a for a in al}
        if nm == 'meta-data' and meta_i is None and attr_str(names.get('name', bytearray(20)), S_) == 'org.godotengine.editor.version':
            meta_i = i
        if nm == 'activity':
            v = attr_str(names['name'], S_)
            if v == 'com.godot.game.GodotApp':
                godot_i = i
            elif v == 'org.godotengine.godot.utils.ProcessPhoenix':
                phoenix_i = i
    assert meta_i is not None and godot_i is not None and phoenix_i is not None
    if any(u16(c, 0) == 0x0102 and el_name(c, S_) == 'activity' and attr_str({attr_name(a, S_): a for a in attrs(c)}['name'], S_) == INICIO for c in C):
        raise SystemExit('manifesto ja tem a atividade Inicio')
    # pedacos da atividade do jogo: intent-filter, action MAIN, category LAUNCHER (e os END de cada um)
    j = godot_i + 1
    depth = 0
    filt_s = filt_e = act_s = act_e = cat_s = cat_e = None
    cats_in_main = set()
    main_filter_end = None
    while True:
        c = C[j]
        t = u16(c, 0)
        if t == 0x0102:
            nm = el_name(c, S_)
            if nm == 'intent-filter' and filt_s is None:
                filt_s = c
            if nm == 'action' and act_s is None:
                act_s, act_e = c, C[j + 1]
            if nm == 'category':
                v = attr_str(attrs(c)[0], S_)
                cats_in_main.add(v)
                if v == 'android.intent.category.LAUNCHER':
                    cat_s, cat_e = c, C[j + 1]
            depth += 1
        elif t == 0x0103:
            nm = el_name(c, S_)
            if nm == 'intent-filter' and filt_e is None:
                filt_e = c
                main_filter_end = j
            if depth == 0:
                break
            depth -= 1
        j += 1
    assert filt_s and filt_e and act_s and cat_s and main_filter_end
    # categoria nova a partir da LAUNCHER
    def cat(name):
        s = bytearray(cat_s)
        a = 36
        struct.pack_into('<I', s, a + 8, idx[name])
        struct.pack_into('<I', s, a + 16, idx[name])
        return [s, bytearray(cat_e)]
    ins = {}
    # 1) LEANBACK na atividade do jogo
    if LEANBACK not in cats_in_main:
        ins.setdefault(main_filter_end, []).extend(cat(LEANBACK))
    # 2) meta-data do plugin, logo depois do meta-data da versao do editor
    ms = bytearray(C[meta_i])
    me = bytearray(C[meta_i + 1])
    al = attrs(ms)
    for a in al:
        n = attr_name(a, S_)
        if n == 'name':
            set_str(a, idx[META_N])
        elif n == 'value':
            set_str(a, idx[META_V])
    ins.setdefault(meta_i + 2, []).extend([make_start(ms, al), me])
    # 3) atividade Inicio (copia da ProcessPhoenix: tema, nome, exported) + excludeFromRecents da do jogo
    ph = C[phoenix_i]
    gal = {attr_name(a, S_): a for a in attrs(C[godot_i])}
    newa = []
    for a in attrs(ph):
        n = attr_name(a, S_)
        if n == 'theme':
            assert a[15] == 0x01
            struct.pack_into('<I', a, 16, THEME_NODISPLAY)
            newa.append(a)
        elif n == 'name':
            set_str(a, idx[INICIO])
            newa.append(a)
        elif n == 'exported':
            struct.pack_into('<I', a, 16, 0xFFFFFFFF)
            newa.append(a)
    ex = bytearray(gal['excludeFromRecents'])
    struct.pack_into('<I', ex, 16, 0xFFFFFFFF)
    newa.append(ex)
    # ordem por id de recurso (o Android procura os atributos assim)
    rmap = rest[:u32(rest, 4)]
    assert u16(rmap, 0) == 0x0180
    ids = [u32(rmap, 8 + 4 * i) for i in range((len(rmap) - 8) // 4)]
    newa.sort(key=lambda a: ids[u32(a, 4)] if u32(a, 4) < len(ids) else 0x7FFFFFFF)
    # fim do elemento ProcessPhoenix
    k = phoenix_i + 1
    d = 0
    while True:
        t = u16(C[k], 0)
        if t == 0x0102:
            d += 1
        elif t == 0x0103:
            if d == 0:
                break
            d -= 1
        k += 1
    act_start = make_start(ph, newa)
    act_end = bytearray(C[k])
    block = [act_start, bytearray(filt_s), bytearray(act_s), bytearray(act_e)] + cat(HOME) + cat(DEFAULT) + [bytearray(filt_e), act_end]
    ins.setdefault(k + 1, []).extend(block)
    out = []
    for i, c in enumerate(C):
        if i in ins:
            out.extend(ins[i])
        out.append(c)
    if len(C) in ins:
        out.extend(ins[len(C)])
    body = pool + b''.join(bytes(c) for c in out)
    return struct.pack('<HHI', 0x0003, 8, 8 + len(body)) + body


def ferramenta(nome):
    for ext in ('', '.bat', '.exe'):
        p = os.path.join(BT, nome + ext)
        if os.path.exists(p):
            return p
    raise SystemExit('nao achei %s em %s' % (nome, BT))


def achar_build_tools(arg):
    if arg:
        return arg
    if os.environ.get('ANDROID_BUILD_TOOLS'):
        return os.environ['ANDROID_BUILD_TOOLS']
    for v in ('ANDROID_HOME', 'ANDROID_SDK_ROOT'):
        base = os.environ.get(v)
        if base:
            vs = glob.glob(os.path.join(base, 'build-tools', '*'))
            vs.sort(key=lambda p: [int(x) if x.isdigit() else 0 for x in os.path.basename(p).replace('-', '.').split('.')])
            if vs:
                return vs[-1]
    raise SystemExit('informe --build-tools PASTA (ou ANDROID_BUILD_TOOLS / ANDROID_HOME)')


def merge_dex(dex_bytes):
    td = tempfile.mkdtemp()
    try:
        open(os.path.join(td, 'g.dex'), 'wb').write(dex_bytes)
        os.mkdir(os.path.join(td, 'o'))
        r = subprocess.run([ferramenta('d8'), '--release', '--min-api', '19', '--output', os.path.join(td, 'o'),
                            os.path.join(td, 'g.dex'), PLUGIN_DEX], stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                           universal_newlines=True)
        if r.returncode != 0 or not os.path.exists(os.path.join(td, 'o', 'classes.dex')):
            raise SystemExit('d8 falhou: ' + r.stderr[-800:])
        if os.path.exists(os.path.join(td, 'o', 'classes2.dex')):
            raise SystemExit('d8 gerou mais de um dex')
        return open(os.path.join(td, 'o', 'classes.dex'), 'rb').read()
    finally:
        shutil.rmtree(td)


def main():
    global BT
    ap = argparse.ArgumentParser(description='Coloca no APK a peca que faz a opcao QUIOSQUE funcionar (um APK so).')
    ap.add_argument('entrada')
    ap.add_argument('saida')
    ap.add_argument('--build-tools')
    ap.add_argument('--ks')
    ap.add_argument('--alias')
    ap.add_argument('--sem-assinar', action='store_true')
    a = ap.parse_args()
    BT = achar_build_tools(a.build_tools)
    if not os.path.exists(PLUGIN_DEX):
        raise SystemExit('falta %s (rode quiosque/compilar.sh)' % PLUGIN_DEX)
    if a.ks and not a.alias:
        raise SystemExit('com --ks informe tambem --alias')
    if a.ks and not os.environ.get('QUIOSQUE_KS_PASS'):
        raise SystemExit('com --ks defina a senha em QUIOSQUE_KS_PASS')
    dst = a.saida
    tmp = dst + '.tmp.apk'
    with zipfile.ZipFile(a.entrada) as zi, zipfile.ZipFile(tmp, 'w') as zo:
        for info in zi.infolist():
            if info.filename.startswith('META-INF/') and info.filename.split('/')[-1].split('.')[-1] in ('SF', 'RSA', 'DSA', 'EC', 'MF'):
                continue      # assinatura antiga sai: o APK e assinado de novo
            data = zi.read(info.filename)
            if info.filename == 'AndroidManifest.xml':
                data = patch_manifest(data)
            elif info.filename == 'classes.dex':
                data = merge_dex(data)
            ni = zipfile.ZipInfo(info.filename, date_time=info.date_time)
            ni.compress_type = info.compress_type
            ni.external_attr = info.external_attr
            zo.writestr(ni, data)
    al = dst if a.sem_assinar else dst + '.al.apk'
    subprocess.run([ferramenta('zipalign'), '-f', '-p', '4', tmp, al], check=True)
    os.remove(tmp)
    if a.sem_assinar:
        print('ok', dst, '(alinhado, SEM assinatura: assine com a chave de sempre)')
        return
    env = dict(os.environ)
    if a.ks:
        env.setdefault('QUIOSQUE_KEY_PASS', env['QUIOSQUE_KS_PASS'])
        sign = ['--ks', a.ks, '--ks-key-alias', a.alias, '--ks-pass', 'env:QUIOSQUE_KS_PASS', '--key-pass', 'env:QUIOSQUE_KEY_PASS']
        quem = 'chave ' + a.alias
    else:
        dk = os.path.join(os.path.expanduser('~'), '.android', 'debug.keystore')
        if not os.path.exists(dk):
            raise SystemExit('sem --ks e sem %s: informe a chave com --ks/--alias' % dk)
        # valores padrao e publicos da chave de depuracao do Android SDK
        sign = ['--ks', dk, '--ks-key-alias', 'androiddebugkey', '--ks-pass', 'pass:android', '--key-pass', 'pass:android']
        quem = 'chave de DEPURACAO do SDK'
    subprocess.run([ferramenta('apksigner'), 'sign'] + sign + ['--out', dst, al], check=True, env=env)
    os.remove(al)
    if os.path.exists(dst + '.idsig'):
        os.remove(dst + '.idsig')
    subprocess.run([ferramenta('apksigner'), 'verify', dst], check=True)
    print('ok', dst, '(um APK so, quiosque liga/desliga nas configuracoes; assinado com a %s)' % quem)


if __name__ == '__main__':
    main()
