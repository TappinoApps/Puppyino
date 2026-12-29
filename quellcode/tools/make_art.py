"""Erzeugt alle Grafiken von Puppyino als SVG. Aufruf: python3 tools/make_art.py [--drafts ORDNER]"""
import sys, json, math, os
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
ART = os.path.join(ROOT, 'art')

# --- Hunde-Entwuerfe -------------------------------------------------------
DOGS = {
 'karamell': dict(hi='#F9C98A', fur='#EDA95C', lo='#D98C42', light='#FFF1DC', light2='#FBDDB8', ear='#B9692F', ear2='#96501F', nose='#4B2E2A',
                  collar='#3FA7A0', collar2='#2C857F', line=None, patch=None, fluffy=False, ears='flop'),
 'flecki':   dict(hi='#FFFFFF', fur='#FFFDF8', lo='#F3EADF', light='#FFFFFF', light2='#FFF6EA', ear='#A9653A', ear2='#8C4F2B', nose='#3B2A2A',
                  collar='#E4572E', collar2='#B93E1C', line='#4A3030', patch='#A9653A', fluffy=False, ears='flop'),
 'wolke':    dict(hi='#FFFFFF', fur='#E9E6F2', lo='#C9C4DD', light='#FFFFFF', light2='#F4F1FA', ear='#A79FC6', ear2='#8A81AE', nose='#4A4060',
                  collar='#F2A03D', collar2='#CF7F20', line=None, patch=None, fluffy=True, ears='small'),
}

# Kaetzchen und Haeschen teilen sich den Koerperbau mit dem Welpen, damit jede Aufgabe und jedes Kleid passt.
PETS = {
 'cat':   dict(hi='#D3DAE8', fur='#AEB8CE', lo='#8893B0', light='#FFFFFF', light2='#EEF1F8', ear='#AEB8CE', ear2='#8893B0', nose='#E8798A',
               collar='#EC5E94', collar2='#C43F74', line=None, patch=None, fluffy=False, ears='cat'),
 'bunny': dict(hi='#FFFDF9', fur='#F3E3D3', lo='#D9BEA8', light='#FFFFFF', light2='#FFF6EC', ear='#F3E3D3', ear2='#D9BEA8', nose='#EE8C9C',
               collar='#8E7BD8', collar2='#6B59B8', line=None, patch=None, fluffy=False, ears='bunny'),
}

def grad(i, a, b, c=None, cx=.4, cy=.3, r=.8):
    mid = f'<stop offset=".55" stop-color="{b}"/>' if c else ''
    return f'<radialGradient id="{i}" cx="{cx}" cy="{cy}" r="{r}"><stop offset="0" stop-color="{a}"/>{mid}<stop offset="1" stop-color="{c or b}"/></radialGradient>'

def cloud(cx, cy, rx, ry, n, amp):
    """Wolkiger Umriss fuer flauschiges Fell."""
    pts = [(cx + rx*math.cos(2*math.pi*i/n - math.pi/2), cy + ry*math.sin(2*math.pi*i/n - math.pi/2)) for i in range(n)]
    d = f'M{pts[0][0]:.1f} {pts[0][1]:.1f}'
    for i in range(n):
        a, b = pts[i], pts[(i+1) % n]
        mx, my = (a[0]+b[0])/2, (a[1]+b[1])/2
        k = 1 + amp
        qx, qy = cx+(mx-cx)*k, cy+(my-cy)*k
        d += f'Q{qx:.1f} {qy:.1f} {b[0]:.1f} {b[1]:.1f}'
    return d + 'Z'

def dog_parts(p):
    ln = f'stroke="{p["line"]}" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"' if p['line'] else ''
    soft = p['line'] or p['lo']
    F = grad('f', p['hi'], p['fur'], p['lo'])
    L = grad('l', p['light'], p['light'], p['light2'], .5, .4, .7)
    E = grad('e', p['ear'], p['ear'], p['ear2'], .5, .2, .9)
    C = grad('c', p['collar'], p['collar'], p['collar2'], .5, .3, .8)
    eye = '#33222B'
    P = {}
    # name: (viewBox, pivot, inhalt)
    if p['fluffy']:
        tail = f'<path d="{cloud(150,-128,46,54,9,.30)}" fill="url(#f)" {ln}/><path d="M95 -60Q120 -70 130 -95" stroke="{p["lo"]}" stroke-width="34" stroke-linecap="round" fill="none"/>'
    elif p['ears'] == 'cat':
        tail = ('<path d="M92 -40C150 -30 176 -70 164 -112C156 -142 176 -168 196 -160" stroke="url(#f)" stroke-width="32" stroke-linecap="round" fill="none"/>'.replace('url(#f)', p['fur'])
                + f'<path d="M147 -55L166 -72M150 -96L178 -96" stroke="{p["lo"]}" stroke-width="10" stroke-linecap="round"/><circle cx="194" cy="-160" r="18" fill="{p["light"]}"/>')
    elif p['ears'] == 'bunny':
        tail = f'<path d="{cloud(112,-62,34,32,9,.3)}" fill="{p["light"]}" stroke="{p["lo"]}" stroke-width="4"/>'
    else:
        tip = p['patch'] or p['light']
        tail = (f'<path d="M78 -72C120 -62 150 -92 152 -136C153 -164 178 -176 192 -154C206 -110 168 -30 84 -30Z" fill="url(#f)" {ln}/>'
                f'<path d="M152 -138C153 -164 178 -176 192 -154C196 -141 195 -130 192 -118C182 -122 176 -134 168 -130C160 -127 156 -134 152 -138Z" fill="{tip}" {ln}/>')
    P['tail'] = ((60,-215,170,200), (88,-52), F+L, tail)

    if p['fluffy']:
        torso = f'<path d="{cloud(0,-112,98,104,16,.17)}" fill="url(#f)"/><path d="{cloud(0,-128,56,62,11,.2)}" fill="url(#l)"/>'
    else:
        torso = (f'<path d="M0 -232C62 -232 92 -178 108 -110C122 -44 92 -8 0 -8C-92 -8 -122 -44 -108 -110C-92 -178 -62 -232 0 -232Z" fill="url(#f)" {ln}/>'
                 f'<path d="M0 -212C40 -212 58 -160 58 -112C58 -66 36 -40 0 -40C-36 -40 -58 -66 -58 -112C-58 -160 -40 -212 0 -212Z" fill="url(#l)"/>')
        if p['patch']:
            torso += f'<path d="M66 -186C92 -150 104 -118 108 -84C84 -78 70 -104 68 -126C66 -150 58 -164 66 -186Z" fill="{p["patch"]}"/>'
    def foot(s):
        x = 84*s
        return (f'<ellipse cx="{x}" cy="-24" rx="52" ry="29" fill="url(#f)" {ln}/>'
                f'<ellipse cx="{x}" cy="-16" rx="22" ry="13" fill="#F4A6A0" opacity=".85"/>'
                + ''.join(f'<ellipse cx="{x+dx}" cy="{dy}" rx="7" ry="6" fill="#F4A6A0" opacity=".85"/>' for dx, dy in ((-20,-34),(0,-39),(20,-34))))
    def leg(s):
        x = 35*s
        side = f'M{x-27} -112C{x-29} -80 {x-29} -50 {x-31} -24C{x-32} -2 {x+32} -2 {x+31} -24C{x+29} -50 {x+29} -80 {x+27} -112'
        edge = f'<path d="{side}" fill="none" {ln}/>' if ln else f'<path d="M{x-28} -78C{x-29} -58 {x-30} -40 {x-31} -24C{x-32} -2 {x+32} -2 {x+31} -24C{x+30} -40 {x+29} -58 {x+28} -78" stroke="{soft}" stroke-width="3.5" fill="none" stroke-linecap="round" opacity=".75"/>'
        return (f'<path d="{side}C{x+20} -150 {x-20} -150 {x-27} -112Z" fill="url(#g)"/>' + edge
                + ''.join(f'<path d="M{x+dx} -21V-11" stroke="{soft}" stroke-width="4.5" stroke-linecap="round"/>' for dx in (-10,10)))
    G = f'<linearGradient id="g" gradientUnits="userSpaceOnUse" x1="0" y1="-138" x2="0" y2="-70"><stop offset="0" stop-color="{p["fur"]}" stop-opacity="0"/><stop offset="1" stop-color="{p["fur"]}"/></linearGradient>'
    P['body'] = ((-150,-245,300,250), (0,0), F+L+G, foot(-1)+foot(1)+torso+leg(-1)+leg(1))
    P['collar'] = ((-85,-235,170,90), (0,-200), C,
        f'<path d="M-70 -218Q0 -172 70 -218L74 -196Q0 -148 -74 -196Z" fill="url(#c)" {ln}/>'
        f'<circle cx="0" cy="-168" r="17" fill="#FFD35C" stroke="#E2A92B" stroke-width="4"/>'
        '<path d="M0 -160C-13 -169 -7 -179 0 -173C7 -179 13 -169 0 -160Z" fill="#E2832B"/>')

    # Kopf
    if p['fluffy']:
        hd = f'<path d="{cloud(0,-300,126,104,18,.15)}" fill="url(#f)"/><path d="{cloud(0,-396,34,22,7,.35)}" fill="url(#l)"/>'
    else:
        hd = f'<path d="M0 -412C76 -412 128 -372 138 -304C147 -240 96 -196 0 -196C-96 -196 -147 -240 -138 -304C-128 -372 -76 -412 0 -412Z" fill="url(#f)" {ln}/>'
        if p['ears'] == 'cat':
            hd += f'<path d="M0 -406V-364M-32 -402L-24 -368M32 -402L24 -368M-134 -300L-106 -296M-130 -270L-108 -274M134 -300L106 -296M130 -270L108 -274" stroke="{p["lo"]}" stroke-width="12" stroke-linecap="round" fill="none"/>'
        elif p['ears'] == 'bunny':
            hd += f'<path d="{cloud(0,-404,26,16,7,.4)}" fill="url(#l)" stroke="{p["lo"]}" stroke-width="3"/>'
        elif p['patch']:
            hd += f'<path d="M22 -407C82 -402 126 -366 134 -306C136 -284 120 -268 92 -270C52 -272 24 -300 20 -340C17 -366 12 -392 22 -407Z" fill="{p["patch"]}"/>'
        else:
            hd += f'<path d="M0 -410C20 -410 24 -380 18 -346C14 -320 10 -300 0 -300C-10 -300 -14 -320 -18 -346C-24 -380 -20 -410 0 -410Z" fill="url(#l)"/>'
    hd += '<ellipse cx="-96" cy="-262" rx="23" ry="15" fill="#F58F86" opacity=".5"/><ellipse cx="96" cy="-262" rx="23" ry="15" fill="#F58F86" opacity=".5"/>'
    hd += '<path d="M0 -300C40 -300 66 -276 66 -250C66 -222 38 -208 0 -208C-38 -208 -66 -222 -66 -250C-66 -276 -40 -300 0 -300Z" fill="url(#l)"/>'
    P['head'] = ((-165,-440,330,260), (0,-215), F+L, hd)
    nose = (f'<path d="M-24 -290C-24 -302 24 -302 24 -290C24 -276 9 -266 0 -266C-9 -266 -24 -276 -24 -290Z" fill="{p["nose"]}"/>'
            '<ellipse cx="-8" cy="-291" rx="8" ry="4" fill="#fff" opacity=".55"/>')
    if p['ears'] in ('cat', 'bunny'):
        nose = f'<path d="M-15 -288C-15 -297 15 -297 15 -288C15 -278 6 -270 0 -270C-6 -270 -15 -278 -15 -288Z" fill="{p["nose"]}"/><ellipse cx="-5" cy="-289" rx="5" ry="2.6" fill="#fff" opacity=".6"/>'
    if p['ears'] == 'cat':
        P['nose'] = ((-130,-306,260,80), (0,-215), '', nose + '<path d="M-52 -262L-120 -274M-52 -250L-122 -248M52 -262L120 -274M52 -250L122 -248" stroke="#fff" stroke-width="5" stroke-linecap="round"/>')
    else:
        P['nose'] = ((-30,-306,60,46), (0,-215), '', nose)
    m = p['line'] or '#6B4038'
    P['mouth_smile'] = ((-45,-270,90,60), (0,-215), '', f'<path d="M0 -266V-250M-28 -250Q-14 -232 0 -249Q14 -232 28 -250" stroke="{m}" stroke-width="6" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')
    if p['ears'] == 'bunny':  # Hasenzaehne
        vb, pv, d0, b0 = P['mouth_smile']
        P['mouth_smile'] = (vb, pv, d0, '<path d="M-10 -245H10V-229Q10 -224 5 -224H-5Q-10 -224 -10 -229Z" fill="#fff" stroke="#D9BEA8" stroke-width="3"/><path d="M0 -244V-226" stroke="#D9BEA8" stroke-width="2.5"/>' + b0)
    P['mouth_open'] = ((-45,-270,90,80), (0,-215), '',
        f'<path d="M-26 -249Q-13 -240 0 -249Q13 -240 26 -249C28 -216 14 -200 0 -200C-14 -200 -28 -216 -26 -249Z" fill="#8E2F3C"/>'
        '<path d="M-17 -221C-17 -232 17 -232 17 -221C16 -207 8 -201 0 -201C-8 -201 -16 -207 -17 -221Z" fill="#FF8A92"/>'
        f'<path d="M0 -266V-250M-30 -251Q-14 -236 0 -249Q14 -236 30 -251" stroke="{m}" stroke-width="6" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')
    def eyes(f): return f(-58)+f(58)
    P['eyes_open'] = ((-90,-350,180,70), (0,-215), '', eyes(lambda x:
        (f'<ellipse cx="{x}" cy="-315" rx="25" ry="29" fill="#FFF8EE"/>' if p['patch'] and x > 0 else '') +
        f'<ellipse cx="{x}" cy="-315" rx="20" ry="24" fill="{eye}"/><ellipse cx="{x}" cy="-304" rx="12" ry="9" fill="#7A4B3E" opacity=".8"/>'
        f'<circle cx="{x-6}" cy="-324" r="8" fill="#fff"/><circle cx="{x+8}" cy="-307" r="3.6" fill="#fff"/>'))
    def lid(x): return '#FFF8EE' if p['patch'] and x > 0 else eye
    P['eyes_closed'] = ((-90,-350,180,70), (0,-215), '', eyes(lambda x: f'<path d="M{x-20} -314Q{x} -298 {x+20} -314" stroke="{lid(x)}" stroke-width="8" fill="none" stroke-linecap="round"/>'))
    P['eyes_happy'] = ((-90,-350,180,70), (0,-215), '', eyes(lambda x: f'<path d="M{x-20} -306Q{x} -336 {x+20} -306" stroke="{lid(x)}" stroke-width="8" fill="none" stroke-linecap="round"/>'))
    # Weit offenes Maul fuer den Zahnarzt
    fang = lambda x, y, k: f'<path d="M{x-10} {y}H{x+10}L{x} {y+26*k}Z" fill="#fff" stroke="#fff" stroke-width="5" stroke-linejoin="round"/>'
    if p['ears'] == 'bunny': fang = lambda x, y, k: f'<rect x="{x-7}" y="{y-6 if k > 0 else y-14}" width="14" height="16" rx="5" fill="#fff"/>'
    P['mouth_wide'] = ((-95,-280,190,125), (0,-215), '<clipPath id="mw"><path d="M-68 -240C-60 -268 60 -268 68 -240C72 -194 44 -170 0 -170C-44 -170 -72 -194 -68 -240Z"/></clipPath>',
        f'<ellipse cx="0" cy="-212" rx="84" ry="52" fill="{p["light"]}"/><path d="M-68 -240C-60 -268 60 -268 68 -240C72 -194 44 -170 0 -170C-44 -170 -72 -194 -68 -240Z" fill="#8E2F3C" stroke="{m}" stroke-width="6"/><g clip-path="url(#mw)"><ellipse cx="0" cy="-184" rx="40" ry="22" fill="#FF8A92"/>'
        + ''.join(f'<rect x="{x}" y="-256" width="17" height="19" rx="5" fill="#fff"/>' for x in (-28,-9,11)) + fang(-43,-250,1) + fang(43,-250,1)
        + ''.join(f'<rect x="{x}" y="-198" width="16" height="17" rx="5" fill="#fff"/>' for x in (-27,-8,11)) + fang(-40,-184,-.8) + fang(40,-184,-.8) + '</g>')
    br = p['line'] or p['ear2']
    P['brows'] = ((-95,-375,190,45), (0,-215), '', f'<path d="M-78 -344Q-60 -358 -40 -362M78 -344Q60 -358 40 -362" stroke="{br}" stroke-width="8" fill="none" stroke-linecap="round"/>')
    P['mouth_sad'] = ((-45,-270,90,60), (0,-215), '', f'<path d="M0 -266V-250M-20 -238Q0 -256 20 -238" stroke="{m}" stroke-width="6" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')
    for side, s in (('l',-1),('r',1)):
        col = 'url(#e)'
        if p['ears'] == 'flop':
            d = f'M{70*s} -400C{112*s} -418 {160*s} -388 {172*s} -326C{181*s} -276 {168*s} -232 {140*s} -232C{112*s} -232 {112*s} -280 {106*s} -318C{102*s} -346 {84*s} -368 {70*s} -400Z'
            pv = (92*s,-388)
            ear = f'<path d="{d}" fill="{col}" {ln}/>'
        elif p['ears'] == 'cat':
            pv = (84*s,-366)
            ear = (f'<path d="M{34*s} -384C{58*s} -424 {92*s} -462 {118*s} -470C{130*s} -472 {140*s} -462 {141*s} -446C{144*s} -404 {140*s} -352 {128*s} -318Z" fill="{col}" stroke="{p["fur"]}" stroke-width="6" stroke-linejoin="round"/>'
                   f'<path d="M{68*s} -392C{84*s} -418 {102*s} -438 {116*s} -444C{124*s} -414 {122*s} -378 {114*s} -350Z" fill="#F7BFC6"/>')
        elif p['ears'] == 'bunny':
            pv = (60*s,-380)
            ear = (f'<g transform="rotate({13*s} {60*s} -380)"><path d="M{26*s} -372C{10*s} -440 {20*s} -530 {58*s} -532C{98*s} -530 {106*s} -440 {92*s} -368Z" fill="{p["fur"]}" stroke="{p["lo"]}" stroke-width="4"/>'
                   f'<path d="M{44*s} -384C{34*s} -440 {40*s} -506 {59*s} -508C{80*s} -506 {86*s} -440 {76*s} -382Z" fill="#F7BFC6"/></g>')
        else:
            d = f'M{62*s} -384C{72*s} -430 {110*s} -452 {130*s} -430C{150*s} -404 {142*s} -352 {118*s} -336Z'
            pv = (92*s,-360)
            ear = f'<path d="{d}" fill="{col}"/><path d="M{84*s} -384C{90*s} -410 {110*s} -424 {120*s} -412C{130*s} -396 {126*s} -372 {112*s} -362Z" fill="#F7BFC6"/>'
        x0 = 40 if s > 0 else -200
        if p['ears'] in ('cat', 'bunny'): P['ear_'+side] = ((0 if s > 0 else -170,-545,170,250), pv, E, ear)
        else: P['ear_'+side] = ((x0,-462,160,240), pv, E, ear)
    return P

ORDER = ['tail','body','collar','head','eyes_open','nose','mouth_smile','ear_l','ear_r']

def svg(vb, defs, body, scale=1.0):
    x, y, w, h = vb
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w*scale:g}" height="{h*scale:g}" viewBox="{x} {y} {w} {h}">'
            f'<defs>{defs}</defs>{body}</svg>\n')

def write(name, vb, defs, body, scale=1.0):
    with open(os.path.join(ART, name + '.svg'), 'w') as f: f.write(svg(vb, defs, body, scale))

# --- Kulissen und Gegenstaende --------------------------------------------
BGBOX = (-380,-200,2040,1120)

def room():
    d = ('<linearGradient id="w" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FBE3C6"/><stop offset="1" stop-color="#F8D3B0"/></linearGradient>'
         '<linearGradient id="fl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#C98B5E"/><stop offset="1" stop-color="#B47448"/></linearGradient>'
         '<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8FD3EE"/><stop offset="1" stop-color="#D9F3F5"/></linearGradient>'
         '<radialGradient id="rug" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#8CCFC4"/><stop offset="1" stop-color="#6BB8AE"/></radialGradient>')
    b = '<rect x="-380" y="-200" width="2040" height="720" fill="url(#w)"/>'
    for i in range(-3, 14):
        b += f'<rect x="{i*120+20}" y="-200" width="60" height="720" fill="#fff" opacity=".16"/>'
    b += '<rect x="-380" y="500" width="2040" height="420" fill="url(#fl)"/>'
    for y in (560, 640, 740, 850): b += f'<rect x="-380" y="{y}" width="2040" height="4" fill="#9A5F38" opacity=".35"/>'
    for x, y, h in ((-200,504,56),(260,504,56),(900,504,56),(1380,504,56),(40,564,76),(1130,564,76),(1500,564,76),(-120,644,96),(340,644,96),(980,644,96)):
        b += f'<rect x="{x}" y="{y}" width="4" height="{h}" fill="#9A5F38" opacity=".35"/>'
    b += '<rect x="-380" y="478" width="2040" height="28" fill="#FFF6EA"/><rect x="-380" y="502" width="2040" height="5" fill="#D9B594"/>'
    # Fenster
    b += '<rect x="120" y="50" width="290" height="270" rx="26" fill="#FFF6EA"/><rect x="140" y="70" width="250" height="230" rx="14" fill="url(#sky)"/>'
    b += '<circle cx="335" cy="122" r="27" fill="#FFE07A"/><path d="M140 262Q200 214 262 250Q330 210 390 252V286Q390 300 376 300H154Q140 300 140 286Z" fill="#9BD08A"/>'
    b += '<path d="M176 150a20 20 0 0 1 34-14a24 24 0 0 1 44 8a16 16 0 0 1 0 32H186a14 14 0 0 1-10-26Z" fill="#fff" opacity=".45"/>'
    b += '<rect x="259" y="70" width="12" height="230" fill="#FFF6EA"/><rect x="104" y="312" width="322" height="22" rx="11" fill="#FFF6EA"/>'
    b += '<path d="M96 36H190C184 130 150 210 102 262Q92 150 96 36ZM434 36H340C346 130 380 210 428 262Q438 150 434 36Z" fill="#F2917E"/><path d="M130 36Q132 130 112 220M400 36Q398 130 418 220" stroke="#DB7766" stroke-width="5" fill="none"/>'
    b += '<rect x="78" y="24" width="374" height="16" rx="8" fill="#B4764A"/><circle cx="78" cy="32" r="13" fill="#B4764A"/><circle cx="452" cy="32" r="13" fill="#B4764A"/>'
    # Bild und Regal
    b += '<rect x="905" y="70" width="150" height="130" rx="16" fill="#B4764A"/><rect x="920" y="85" width="120" height="100" rx="8" fill="#FFF6EA"/><path d="M980 168C934 138 952 102 980 124C1008 102 1026 138 980 168Z" fill="#F2917E"/>'
    b += '<rect x="1110" y="250" width="270" height="20" rx="10" fill="#B4764A"/>'
    for x, w, h, c in ((1130,28,92,'#6BB8AE'),(1161,24,78,'#F7B955'),(1188,30,98,'#F2917E')): b += f'<rect x="{x}" y="{250-h}" width="{w}" height="{h}" rx="5" fill="{c}"/>'
    b += '<path d="M1282 250L1274 206H1336L1328 250Z" fill="#FFF6EA"/><path d="M1305 206C1270 190 1268 156 1276 150C1296 158 1304 180 1305 206C1300 160 1310 132 1322 128C1334 150 1322 184 1305 206C1318 180 1336 168 1350 172C1348 192 1328 206 1305 206Z" fill="#6FB36B"/>'
    # Teppich
    b += '<ellipse cx="640" cy="640" rx="430" ry="92" fill="#4F9B92" opacity=".35"/><ellipse cx="640" cy="632" rx="430" ry="92" fill="#FFF6EA"/><ellipse cx="640" cy="632" rx="408" ry="82" fill="url(#rug)"/><ellipse cx="640" cy="632" rx="330" ry="62" fill="none" stroke="#FFF6EA" stroke-width="7" stroke-dasharray="2 24" stroke-linecap="round"/>'
    write('room', BGBOX, d, b, .75)

def bathroom():
    d = ('<linearGradient id="w" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#CDEBF0"/><stop offset="1" stop-color="#B2DDE6"/></linearGradient>'
         '<linearGradient id="fl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F3E3CF"/><stop offset="1" stop-color="#E2CBB0"/></linearGradient>')
    b = '<rect x="-380" y="-200" width="2040" height="740" fill="url(#w)"/>'
    for x in range(-380, 1660, 100): b += f'<rect x="{x}" y="-200" width="4" height="740" fill="#fff" opacity=".55"/>'
    for y in range(-160, 540, 100): b += f'<rect x="-380" y="{y}" width="2040" height="4" fill="#fff" opacity=".55"/>'
    for i, (x, y) in enumerate(((-280,-60),(20,40),(120,340),(-180,240),(1020,140),(1220,-60),(1420,340),(1120,340),(420,-60),(820,40),(1520,40))):
        b += f'<rect x="{x+4}" y="{y+4}" width="96" height="96" fill="{("#8CCFC4","#FAD0A8","#A9D3EC")[i%3]}" opacity=".6"/>'
    b += '<rect x="-380" y="528" width="2040" height="400" fill="url(#fl)"/><rect x="-380" y="516" width="2040" height="18" fill="#fff"/>'
    b += '<circle cx="250" cy="180" r="92" fill="#fff"/><circle cx="250" cy="180" r="76" fill="#9FD8E8"/><path d="M196 194Q214 140 262 128" stroke="#fff" stroke-width="12" stroke-linecap="round" fill="none" opacity=".8"/>'
    b += '<rect x="1010" y="270" width="230" height="18" rx="9" fill="#B4764A"/><rect x="1034" y="196" width="46" height="74" rx="13" fill="#F2917E"/><rect x="1046" y="178" width="22" height="22" rx="5" fill="#FFF6EA"/><rect x="1094" y="214" width="42" height="56" rx="11" fill="#F7B955"/><rect x="1104" y="198" width="22" height="20" rx="5" fill="#FFF6EA"/>'
    b += '<path d="M1160 270Q1152 232 1184 232Q1184 208 1204 208Q1226 208 1224 228Q1246 236 1232 270Z" fill="#FFD84D"/><circle cx="1210" cy="223" r="4" fill="#4B2E2A"/><path d="M1224 226L1244 230L1224 238Z" fill="#F08A3C"/>'
    b += '<ellipse cx="640" cy="690" rx="470" ry="56" fill="#fff" opacity=".85"/><ellipse cx="640" cy="690" rx="446" ry="46" fill="#F9C9B6"/>'
    write('bathroom', BGBOX, d, b, .75)

def props():
    # Wanne: hinterer Rand, Vorderseite (Hund sitzt dazwischen); Ursprung = Mitte Oberkante
    g = '<linearGradient id="t" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#D5E6F2"/></linearGradient><linearGradient id="wa" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#A6E0F2"/><stop offset="1" stop-color="#6CC3E4"/></linearGradient>'
    write('tub_back', (-370,-60,740,120), g, '<ellipse cx="0" cy="0" rx="350" ry="46" fill="#EAF4FA"/><ellipse cx="0" cy="6" rx="318" ry="34" fill="url(#wa)"/>')
    write('tub_front', (-370,-20,740,270), g,
        '<path d="M-240 200L-262 236M240 200L262 236" stroke="#F7B955" stroke-width="30" stroke-linecap="round"/>'
        '<path d="M-350 0C-340 150 -280 214 -180 214H180C280 214 340 150 350 0C330 34 190 46 0 46C-190 46 -330 34 -350 0Z" fill="url(#t)"/>'
        '<path d="M-350 0C-330 34 -190 46 0 46C190 46 330 34 350 0" stroke="#fff" stroke-width="22" stroke-linecap="round" fill="none"/>'
        '<path d="M-300 66C-286 130 -250 170 -200 180" stroke="#fff" stroke-width="16" stroke-linecap="round" fill="none" opacity=".9"/>'
        '<path d="M0 152C-46 122 -28 86 0 108C28 86 46 122 0 152Z" fill="#8CCFC4"/>')
    bw = '<linearGradient id="b" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5DBBB2"/><stop offset="1" stop-color="#3A948C"/></linearGradient>'
    base = ('<ellipse cx="0" cy="58" rx="100" ry="14" fill="#000" opacity=".12"/><path d="M-82 -18L-104 40Q-106 60 -84 60H84Q106 60 104 40L82 -18Z" fill="url(#b)"/>'
            '<ellipse cx="0" cy="-18" rx="82" ry="23" fill="#2F7F78"/>')
    bone = '<g fill="#FFF6EA"><rect x="-26" y="10" width="52" height="17" rx="6"/><circle cx="-28" cy="11" r="11"/><circle cx="-28" cy="26" r="11"/><circle cx="28" cy="11" r="11"/><circle cx="28" cy="26" r="11"/></g>'
    write('bowl', (-115,-80,230,160), bw, base + bone)
    kib = '<path d="M-74 -18C-66 -52 -30 -66 0 -66C30 -66 66 -52 74 -18C50 2 -50 2 -74 -18Z" fill="#A5632F"/>'
    for i, (x, y) in enumerate(((-48,-26),(-18,-20),(16,-20),(46,-26),(-32,-42),(0,-38),(32,-42),(-12,-55),(16,-54))):
        kib += f'<ellipse cx="{x}" cy="{y}" rx="16" ry="11" fill="{("#C98046","#D9934F","#BC7038")[i%3]}"/><ellipse cx="{x-4}" cy="{y-4}" rx="5" ry="3" fill="#F0B980"/>'
    write('food', (-115,-80,230,160), '', kib)
    write('sponge', (-85,-65,170,130), '<linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFDF6B"/><stop offset="1" stop-color="#F3B93A"/></linearGradient>',
        '<rect x="-72" y="-48" width="144" height="96" rx="30" fill="url(#s)"/>' + ''.join(f'<ellipse cx="{x}" cy="{y}" rx="{r}" ry="{r*.8}" fill="#D99A22" opacity=".6"/>' for x,y,r in ((-42,-18,9),(-10,-26,6),(28,-20,10),(50,10,7),(12,8,8),(-26,20,10),(-54,12,5),(24,30,6))) +
        '<path d="M-50 -36Q0 -46 44 -36" stroke="#fff" stroke-width="7" stroke-linecap="round" opacity=".6" fill="none"/>')
    write('shower', (-90,-120,180,190), '<linearGradient id="m" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F7A090"/><stop offset="1" stop-color="#E4705D"/></linearGradient>',
        '<path d="M18 -10C30 -60 54 -88 78 -106" stroke="#E4705D" stroke-width="28" stroke-linecap="round" fill="none"/><path d="M-70 34C-70 -20 -34 -38 0 -38C34 -38 70 -20 70 34Z" fill="url(#m)"/><rect x="-78" y="28" width="156" height="24" rx="12" fill="#FFF6EA"/>' +
        ''.join(f'<circle cx="{x}" cy="42" r="5" fill="#5FB7DA"/>' for x in (-54,-27,0,27,54)) + '<path d="M-46 8Q-36 -18 -8 -22" stroke="#fff" stroke-width="8" stroke-linecap="round" fill="none" opacity=".6"/>')
    bub = '<radialGradient id="u" cx=".4" cy=".35" r=".7"><stop offset="0" stop-color="#fff" stop-opacity=".25"/><stop offset=".7" stop-color="#CDEFFA" stop-opacity=".45"/><stop offset="1" stop-color="#fff" stop-opacity=".95"/></radialGradient>'
    write('bubble', (-32,-32,64,64), bub, '<circle r="29" fill="url(#u)"/><ellipse cx="-10" cy="-12" rx="7" ry="5" fill="#fff"/>')
    write('foam', (-50,-50,100,100), '<radialGradient id="o" cx=".4" cy=".3" r=".8"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#D3EBF7"/></radialGradient>',
        ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#o)"/>' for x,y,r in ((-18,8,24),(18,10,25),(0,-14,27),(24,-12,15),(-26,-12,14),(0,22,20))))
    write('drop', (-14,-20,28,40), '', '<path d="M0 -17C8 -4 11 2 11 7A11 11 0 0 1 -11 7C-11 2 -8 -4 0 -17Z" fill="#6CC3E4"/><ellipse cx="-4" cy="7" rx="3" ry="5" fill="#fff" opacity=".8"/>')
    # Matschspritzer: hell und klein, damit sie freundlich wirken
    for i, (blobs, dots) in enumerate(((((0,0,24,17),(-14,8,13,10),(15,-7,13,10)), ((32,10,5),(-30,-10,4),(8,24,4))),
                                       (((0,0,20,20),(10,10,14,10),(-12,-6,12,9)), ((-26,14,5),(26,-12,4),(-4,-28,4))))):
        write(f'mud{i}', (-50,-45,100,90), '', '<g fill="#8F6A48">' + ''.join(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}"/>' for x,y,rx,ry in blobs)
              + ''.join(f'<circle cx="{x}" cy="{y}" r="{r}"/>' for x,y,r in dots) + '</g><ellipse cx="-6" cy="-6" rx="7" ry="4" fill="#C09A74"/>')
    write('heart', (-34,-32,68,64), '', '<path d="M0 26C-48 -6 -26 -40 0 -16C26 -40 48 -6 0 26Z" fill="#F2656B"/><ellipse cx="-13" cy="-12" rx="6" ry="5" fill="#fff" opacity=".7"/>')
    write('star', (-34,-34,68,68), '', '<path d="M0 -29Q5 -5 29 0Q5 5 0 29Q-5 5 -29 0Q-5 -5 0 -29Z" fill="#FFD84D"/>')
    write('shadow', (-160,-30,320,60), '', '<ellipse rx="150" ry="24" fill="#5A3A28" opacity=".22"/>')
    write('hand', (-40,-20,110,130), '', '<path d="M-14 -2C-14 -18 12 -18 12 -2V38C14 28 32 28 34 40C38 32 54 36 54 48V72C54 96 38 104 18 104C0 104 -8 96 -16 82L-32 54C-36 42 -22 36 -14 48Z" fill="#fff" stroke="#6B4038" stroke-width="6" stroke-linejoin="round"/>')
    write('thought', (-110,-90,220,215), '', '<circle cx="-62" cy="104" r="11" fill="#fff"/><circle cx="-44" cy="80" r="18" fill="#fff"/><path d="M-60 60C-110 58 -112 0 -78 -14C-82 -62 -24 -86 4 -62C36 -88 92 -62 82 -18C116 2 104 60 60 58C34 82 -34 82 -60 60Z" fill="#fff"/>')
    btn = '<linearGradient id="k" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#FFEBD2"/></linearGradient>'
    write('button', (-100,-100,200,206), btn, '<circle cy="8" r="92" fill="#8A5532" opacity=".35"/><circle r="92" fill="url(#k)"/><circle r="84" fill="none" stroke="#F7B955" stroke-width="7"/>')
    write('icon_tub', (-80,-70,160,140), '', '<path d="M-66 -2H66C64 36 44 50 20 50H-20C-44 50 -64 36 -66 -2Z" fill="#6CC3E4"/><rect x="-74" y="-12" width="148" height="18" rx="9" fill="#4AA9CD"/><path d="M-34 52L-40 62M34 52L40 62" stroke="#F7B955" stroke-width="11" stroke-linecap="round"/><circle cx="-34" cy="-24" r="17" fill="#D3EBF7"/><circle cx="-8" cy="-32" r="22" fill="#E6F5FC"/><circle cx="22" cy="-24" r="17" fill="#D3EBF7"/><circle cx="40" cy="-50" r="9" fill="#D3EBF7"/>')
    write('icon_home', (-70,-70,140,140), '', '<path d="M-42 -6V46Q-42 54 -34 54H34Q42 54 42 46V-6Z" fill="#F9C98A"/><path d="M-58 0L0 -52L58 0" stroke="#E4705D" stroke-width="18" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M-16 54V26A16 16 0 0 1 16 26V54Z" fill="#96501F"/>')

def garden():
    d = ('<linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8FD3EE"/><stop offset="1" stop-color="#E3F6F3"/></linearGradient>'
         '<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#A5D888"/><stop offset="1" stop-color="#79BC68"/></linearGradient>'
         '<radialGradient id="k" cx=".4" cy=".3" r=".8"><stop offset="0" stop-color="#A3D989"/><stop offset="1" stop-color="#6DB267"/></radialGradient>')
    b = '<rect x="-380" y="-200" width="2040" height="760" fill="url(#s)"/><circle cx="960" cy="90" r="70" fill="#FFF0B0" opacity=".6"/><circle cx="960" cy="90" r="50" fill="#FFDF6B"/>'
    for x, y, k in ((330,70,1),(-190,40,1.2),(1330,130,1.1),(700,10,.7)):
        b += f'<g transform="translate({x} {y}) scale({k})"><path d="M-70 26a26 26 0 0 1 4-50a44 44 0 0 1 82-12a32 32 0 0 1 46 62Z" fill="#fff" opacity=".9"/></g>'
    b += '<path d="M-380 430Q-100 300 250 400Q620 280 980 390Q1300 300 1660 410V560H-380Z" fill="#BFE3A4"/>'
    b += '<rect x="-20" y="250" width="54" height="250" rx="16" fill="#A9693F"/><circle cx="7" cy="170" r="115" fill="url(#k)"/><circle cx="-80" cy="230" r="76" fill="url(#k)"/><circle cx="92" cy="226" r="78" fill="url(#k)"/>'
    for x, y in ((-50,170),(40,130),(100,220),(-90,240),(20,235)): b += f'<circle cx="{x}" cy="{y}" r="13" fill="#F2656B"/>'
    b += '<rect x="-380" y="392" width="2040" height="18" fill="#FFF6EA"/><rect x="-380" y="446" width="2040" height="18" fill="#FFF6EA"/>'
    for x in range(-370, 1660, 72): b += f'<path d="M{x} 500V376L{x+19} 354L{x+38} 376V500Z" fill="#FFF6EA"/><path d="M{x+38} 500V376" stroke="#E3D2BC" stroke-width="3"/>'
    b += '<path d="M-380 492H1660V920H-380Z" fill="url(#g)"/>'
    for x, y in ((-220,560),(60,700),(250,540),(420,690),(860,540),(1010,700),(1210,560),(1420,680),(-60,620),(1560,560),(640,535)):
        b += f'<path d="M{x-12} {y}L{x-16} {y-20}M{x} {y}V{y-26}M{x+12} {y}L{x+16} {y-20}" stroke="#5FA557" stroke-width="5" stroke-linecap="round"/>'
    for x, y, c in ((-150,600,'#fff'),(150,570,'#F7A1B5'),(330,650,'#fff'),(960,560,'#FFD84D'),(1130,640,'#F7A1B5'),(1330,590,'#fff'),(90,850,'#FFD84D'),(1000,840,'#fff'),(560,860,'#F7A1B5')):
        b += ''.join(f'<circle cx="{x+9*math.cos(a*1.2566):.1f}" cy="{y+9*math.sin(a*1.2566):.1f}" r="7" fill="{c}"/>' for a in range(5)) + f'<circle cx="{x}" cy="{y}" r="6" fill="#F2A03D"/>'
    write('garden', BGBOX, d, b, .75)

def bedroom():
    d = ('<linearGradient id="w" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8E8CC9"/><stop offset="1" stop-color="#B7A6D6"/></linearGradient>'
         '<linearGradient id="fl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#A97F88"/><stop offset="1" stop-color="#8C6674"/></linearGradient>'
         '<linearGradient id="n" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2F3A78"/><stop offset="1" stop-color="#5A65AE"/></linearGradient>')
    b = '<rect x="-380" y="-200" width="2040" height="720" fill="url(#w)"/>'
    for i in range(-6, 28):
        for j in range(-3, 9):
            x, y = i*74+(j%2)*37, j*62
            if y < 470: b += f'<circle cx="{x}" cy="{y}" r="5" fill="#fff" opacity=".22"/>'
    b += '<rect x="-380" y="500" width="2040" height="420" fill="url(#fl)"/><rect x="-380" y="478" width="2040" height="28" fill="#E9DDF0"/>'
    b += '<rect x="170" y="40" width="270" height="280" rx="26" fill="#E9DDF0"/><rect x="190" y="60" width="230" height="240" rx="14" fill="url(#n)"/><path transform="translate(32 6) " d="M340 100A46 46 0 1 0 372 172A38 38 0 1 1 340 100Z" fill="#FFE9A3"/>'
    for x, y, r in ((225,100,5),(262,150,4),(230,215,6),(300,240,4),(385,240,5),(280,92,3),(330,80,4)): b += f'<circle cx="{x}" cy="{y}" r="{r}" fill="#FFF3C9"/>'
    b += '<rect x="299" y="60" width="12" height="240" fill="#E9DDF0"/><rect x="154" y="312" width="302" height="22" rx="11" fill="#E9DDF0"/>'
    b += '<ellipse cx="640" cy="668" rx="450" ry="80" fill="#E9DDF0"/><ellipse cx="640" cy="668" rx="430" ry="70" fill="#C6A5D2"/>'
    # Nachttisch
    b += '<rect x="970" y="430" width="220" height="22" rx="11" fill="#8A5A48"/><rect x="990" y="450" width="180" height="150" rx="12" fill="#A56F58"/><rect x="1010" y="470" width="140" height="48" rx="10" fill="#8A5A48"/><circle cx="1080" cy="494" r="9" fill="#FFD35C"/><rect x="1010" y="532" width="140" height="48" rx="10" fill="#8A5A48"/><circle cx="1080" cy="556" r="9" fill="#FFD35C"/>'
    write('bedroom', BGBOX, d, b, .75)

def props2():
    # Abstehendes Fellbueschel, zeigt nach oben; das Spiel dreht es nach aussen
    write('tuft', (-45,-60,90,90), '', '<path d="M-26 20C-34 2 -36 -14 -40 -28C-26 -22 -18 -12 -14 -4C-14 -22 -8 -40 2 -54C8 -38 12 -20 12 -4C18 -14 28 -22 40 -26C36 -10 32 6 26 20Q0 30 -26 20Z" fill="#F3B468" stroke="#B9692F" stroke-width="5" stroke-linejoin="round"/><path d="M-12 14Q-16 4 -20 -4M2 12V-18M14 14Q18 4 22 -4" stroke="#B9692F" stroke-width="4" stroke-linecap="round" fill="none" opacity=".7"/>')
    write('brush', (-90,-80,180,160), '<linearGradient id="h" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F7A090"/><stop offset="1" stop-color="#E4705D"/></linearGradient>',
        ''.join(f'<path d="M{x} 6V38" stroke="#FFF6EA" stroke-width="8" stroke-linecap="round"/>' for x in range(-58,64,14)) +
        '<path d="M-76 -6C-76 -40 -40 -50 0 -50C40 -50 76 -40 76 -6C76 10 66 14 50 14H-50C-66 14 -76 10 -76 -6Z" fill="url(#h)"/><path d="M-50 -26Q-20 -38 20 -38" stroke="#fff" stroke-width="8" stroke-linecap="round" opacity=".6" fill="none"/>'
        '<path d="M0 -24C-14 -34 -8 -44 0 -37C8 -44 14 -34 0 -24Z" fill="#FFF6EA" transform="translate(0 12) scale(1.3)"/>')
    write('ball', (-60,-60,120,120), '<radialGradient id="r" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="#FF9A8A"/><stop offset="1" stop-color="#E4574A"/></radialGradient><clipPath id="c"><circle r="52"/></clipPath>',
        '<circle r="52" fill="url(#r)"/><g clip-path="url(#c)"><path d="M-60 -14Q0 -44 60 -14V16Q0 -12 -60 16Z" fill="#FFF6EA"/><circle cx="-2" cy="-14" r="13" fill="#FFD35C"/></g><ellipse cx="-20" cy="-32" rx="12" ry="7" fill="#fff" opacity=".6" transform="rotate(-28 -20 -32)"/>')
    write('plaster', (-90,-45,180,90), '', '<g transform="rotate(-12)"><rect x="-78" y="-26" width="156" height="52" rx="26" fill="#F9BE8E"/><rect x="-28" y="-26" width="56" height="52" fill="#FFE3C6"/><path d="M0 15C-24 -1 -13 -19 0 -8C13 -19 24 -1 0 15Z" fill="#F2656B"/>' +
        ''.join(f'<circle cx="{x}" cy="{y}" r="3.4" fill="#DE9A66"/>' for x in (-60,-44,44,60) for y in (-9,9)) + '</g>')
    write('scratch', (-40,-40,80,80), '', '<circle r="30" fill="#F58F86" opacity=".45"/><path d="M-14 -12L-4 12M0 -16L6 12M14 -10L16 8" stroke="#E0525A" stroke-width="6" stroke-linecap="round"/>')
    write('ring', (-60,-60,120,120), '', '<circle r="50" fill="none" stroke="#FFD84D" stroke-width="9"/>')
    # Koerbchen, Decke, Lampe
    g = '<linearGradient id="b" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#D79A62"/><stop offset="1" stop-color="#AF713F"/></linearGradient><radialGradient id="q"><stop offset="0" stop-color="#FFF6EA"/><stop offset="1" stop-color="#EBD5E8"/></radialGradient>'
    write('bed_back', (-310,-130,620,240), g, '<path d="M-286 -30C-270 -86 -170 -110 0 -110C170 -110 270 -86 286 -30L250 60H-250Z" fill="#AF713F"/><ellipse cx="0" cy="40" rx="262" ry="62" fill="url(#q)"/>')
    wea = ''.join(f'<path d="M{x} {24+ (abs(x)/290)**2*-22:.0f}q22 26 0 {74}" stroke="#96602F" stroke-width="6" fill="none" opacity=".55" stroke-linecap="round"/>' for x in range(-240,260,48))
    write('bed_front', (-310,-40,620,180), g, '<path d="M-292 -22C-250 20 -130 32 0 32C130 32 250 20 292 -22C300 70 240 124 130 124H-130C-240 124 -300 70 -292 -22Z" fill="url(#b)"/>'+wea+'<path d="M-290 -18C-250 22 -130 34 0 34C130 34 250 22 290 -18" stroke="#E8B27D" stroke-width="20" stroke-linecap="round" fill="none"/>')
    dots = ''.join(f'<path transform="translate({x} {y})" d="M0 -13Q2 -2 13 0Q2 2 0 13Q-2 2 -13 0Q-2 -2 0 -13Z" fill="#FFE9A3"/>' for x,y in ((-130,90),(-50,120),(40,90),(125,118),(-95,170),(0,180),(90,175),(-150,235),(-40,240),(60,245),(150,230)))
    write('blanket', (-215,-20,430,320), '<linearGradient id="v" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#6F8FD6"/><stop offset="1" stop-color="#5474BE"/></linearGradient>',
        '<path d="M-170 6Q0 -14 170 6Q200 120 208 298H-208Q-200 120 -170 6Z" fill="url(#v)"/>'+dots+'<path d="M-176 4Q0 -18 176 4Q188 30 184 52Q0 30 -184 52Q-188 30 -176 4Z" fill="#FFF6EA"/>')
    write('lamp', (-90,-130,180,260), '<linearGradient id="y" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFE9A3"/><stop offset="1" stop-color="#FFD062"/></linearGradient>',
        '<rect x="-8" y="0" width="16" height="104" fill="#8A5A48"/><ellipse cx="0" cy="112" rx="48" ry="14" fill="#8A5A48"/><path d="M-44 -116H44L78 8Q0 24 -78 8Z" fill="url(#y)"/><path d="M-32 -96L-52 -10" stroke="#fff" stroke-width="9" stroke-linecap="round" opacity=".6"/><path d="M40 14V52" stroke="#FFD35C" stroke-width="4"/><circle cx="40" cy="58" r="8" fill="#F2656B"/>')
    write('glow', (-300,-300,600,600), '<radialGradient id="gl"><stop offset="0" stop-color="#FFE9A3" stop-opacity=".75"/><stop offset="1" stop-color="#FFE9A3" stop-opacity="0"/></radialGradient>', '<circle r="300" fill="url(#gl)"/>', .6)
    write('zz', (-30,-30,60,60), '', '<path d="M-16 -18H16L-16 18H16" stroke="#FFF6EA" stroke-width="10" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')
    write('icon_sleep', (-70,-70,140,140), '', '<path d="M14 -52A54 54 0 1 0 52 26A44 44 0 1 1 14 -52Z" fill="#7C86D0"/><path d="M30 -34H50L30 -10H50" stroke="#F7B955" stroke-width="8" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')
    write('icon_sun', (-80,-80,160,160), '', ''.join(f'<path transform="rotate({a})" d="M0 -50V-66" stroke="#F7B955" stroke-width="13" stroke-linecap="round"/>' for a in range(0,360,45)) + '<circle r="38" fill="#FFD84D"/><path d="M-14 -4v2M14 -4v2" stroke="#8A5532" stroke-width="8" stroke-linecap="round"/><path d="M-14 12Q0 24 14 12" stroke="#8A5532" stroke-width="6" stroke-linecap="round" fill="none"/>')

# --- Menschenbabys: gleiche Massform wie der Welpe, damit alle Aufgaben passen ---
BABIES = {
 'mia': dict(skin='#FFD9BC', skin2='#F3B68F', hair='#E0A04A', hair2='#C07F2E', suit='#FFD166', suit2='#F0B23C', cheek='#F58F86', style='curl', eye='#3A5A7A'),
 'ben': dict(skin='#A9704A', skin2='#87522F', hair='#33231F', hair2='#1F1412', suit='#5DBBB2', suit2='#3A948C', cheek='#D8604F', style='afro', eye='#2B1B17'),
 'lin': dict(skin='#F6CBA0', skin2='#E0A673', hair='#2E2730', hair2='#1C171E', suit='#F2917E', suit2='#DB6F5C', cheek='#EE7F76', style='bow', eye='#33222B'),
}

def baby_parts(p):
    F = grad('f', p['skin'], p['skin'], p['skin2'], .45, .35, .75)
    S = grad('s', p['suit'], p['suit'], p['suit2'], .45, .3, .8)
    H = grad('h', p['hair'], p['hair'], p['hair2'], .4, .3, .8)
    P = {}
    def arm(s):
        return (f'<path d="M{58*s} -196C{92*s} -196 {122*s} -160 {126*s} -122L{88*s} -108C{84*s} -128 {72*s} -140 {56*s} -146Z" fill="url(#s)"/>'
                f'<circle cx="{110*s}" cy="-100" r="25" fill="url(#f)"/><path d="M{84*s} -106Q{106*s} -124 {130*s} -120" stroke="#FFF6EA" stroke-width="9" stroke-linecap="round" fill="none"/>')
    def leg(s):
        return (f'<path d="M{16*s} -78C{60*s} -96 {112*s} -76 {118*s} -40C{118*s} -10 {30*s} -6 {14*s} -26Z" fill="url(#s)"/>'
                + ''.join(f'<circle cx="{(104+dx)*s}" cy="{dy}" r="{r}" fill="{p["skin"]}" stroke="{p["skin2"]}" stroke-width="2"/>' for dx, dy, r in ((-24,-50,8),(-9,-58,8),(7,-59,8.5),(23,-53,10)))
                + f'<ellipse cx="{104*s}" cy="-30" rx="33" ry="29" fill="url(#f)"/>')
    torso = ('<path d="M0 -226C56 -226 78 -184 88 -120C98 -46 70 -8 0 -8C-70 -8 -98 -46 -88 -120C-78 -184 -56 -226 0 -226Z" fill="url(#s)"/>'
             + ''.join(f'<circle cx="{x}" cy="{y}" r="7" fill="#FFF6EA" opacity=".75"/>' for x,y in ((-48,-96),(0,-84),(48,-96),(-24,-62),(24,-62))))
    P['body'] = ((-150,-245,300,250), (0,0), F+S, arm(-1)+arm(1)+torso+leg(-1)+leg(1))
    P['collar'] = ((-75,-235,150,120), (0,-200), '', '<path d="M-56 -214Q0 -186 56 -214C70 -160 44 -122 0 -122C-44 -122 -70 -160 -56 -214Z" fill="#FFF6EA"/><path d="M-50 -196C-52 -158 -34 -132 0 -132C34 -132 52 -158 50 -196" fill="none" stroke="#EBD0B6" stroke-width="3" stroke-dasharray="7 6"/><path d="M0 -140C-22 -155 -12 -173 0 -163C12 -173 22 -155 0 -140Z" fill="#F2656B"/>')
    hd = '<path d="M0 -410C78 -410 130 -366 134 -302C138 -236 86 -194 0 -194C-86 -194 -138 -236 -134 -302C-130 -366 -78 -410 0 -410Z" fill="url(#f)"/>'
    hd += ''.join(f'<ellipse cx="{x}" cy="-262" rx="25" ry="17" fill="{p["cheek"]}" opacity=".5"/>' for x in (-92,92))
    st = p['style']
    if st == 'curl':
        hd += '<path d="M-124 -330C-124 -392 -70 -424 0 -424C70 -424 124 -392 124 -330C104 -362 74 -372 40 -370C10 -368 -20 -388 -30 -384C-60 -372 -104 -366 -124 -330Z" fill="url(#h)"/><path d="M4 -420C-24 -452 24 -474 34 -446C40 -426 14 -422 14 -438" stroke="'+p['hair']+'" stroke-width="13" stroke-linecap="round" fill="none"/>'
    elif st == 'afro':
        hd += ''.join(f'<circle cx="{132*math.cos(a)*.92:.0f}" cy="{-318-108*math.sin(a):.0f}" r="31" fill="{p["hair"]}"/>' for a in [math.pi*(i/9*.92+.04) for i in range(10)])
        hd += '<path d="M-116 -350C-110 -404 -60 -424 0 -424C60 -424 110 -404 116 -350C90 -366 40 -374 0 -374C-40 -374 -90 -366 -116 -350Z" fill="'+p['hair']+'"/>'
    else:
        hd += '<path d="M-132 -298C-140 -386 -76 -426 0 -426C76 -426 140 -386 132 -298C122 -326 112 -342 100 -352C60 -340 -60 -340 -100 -352C-112 -342 -122 -326 -132 -298Z" fill="url(#h)"/>'
        hd += '<g transform="translate(74 -404) rotate(20)"><path d="M0 0C-16 -28 -46 -26 -44 0C-46 26 -16 28 0 0C16 -28 46 -26 44 0C46 26 16 28 0 0Z" fill="#F2656B"/><circle r="10" fill="#C94450"/></g>'
    P['head'] = ((-170,-480,340,300), (0,-215), F+H, hd)
    P['nose'] = ((-30,-300,60,40), (0,-215), '', f'<path d="M-11 -282Q0 -270 11 -282" stroke="{p["skin2"]}" stroke-width="8" stroke-linecap="round" fill="none"/>')
    m = '#8A3B36' if st != 'afro' else '#4A1F1A'
    P['mouth_smile'] = ((-45,-270,90,60), (0,-215), '', f'<path d="M-26 -248Q0 -224 26 -248" stroke="{m}" stroke-width="7" fill="none" stroke-linecap="round"/>')
    P['mouth_open'] = ((-45,-270,90,80), (0,-215), '', '<path d="M-32 -254Q0 -246 32 -254C32 -222 18 -208 0 -208C-18 -208 -32 -222 -32 -254Z" fill="#8E2F3C"/><path d="M-13 -250H13V-242Q13 -238 9 -238H-9Q-13 -238 -13 -242Z" fill="#fff"/><path d="M-18 -221C-14 -232 14 -232 18 -221C12 -211 6 -209 0 -209C-6 -209 -12 -211 -18 -221Z" fill="#FF8A92"/>')
    P['mouth_sad'] = ((-45,-270,90,60), (0,-215), '', f'<path d="M-20 -234Q0 -252 20 -234" stroke="{m}" stroke-width="7" fill="none" stroke-linecap="round"/>')
    # Weit offener Mund fuer den Zahnarzt
    up = ''.join(f'<rect x="{x}" y="-277" width="{w}" height="{h}" rx="7" fill="#fff"/>' for x,w,h in ((-51,22,20),(-27,26,25),(1,26,25),(29,22,20)))
    lo = ''.join(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="7" fill="#fff"/>' for x,y,w,h in ((-44,-222,20,18),(-22,-220,21,20),(1,-220,21,20),(24,-222,20,18)))
    P['mouth_wide'] = ((-90,-295,180,110), (0,-215), '<clipPath id="mw"><path d="M-68 -262C-60 -290 60 -290 68 -262C72 -216 44 -192 0 -192C-44 -192 -72 -216 -68 -262Z"/></clipPath>',
        '<path d="M-68 -262C-60 -290 60 -290 68 -262C72 -216 44 -192 0 -192C-44 -192 -72 -216 -68 -262Z" fill="#8E2F3C" stroke="#D9706B" stroke-width="7"/><g clip-path="url(#mw)"><ellipse cx="0" cy="-206" rx="42" ry="20" fill="#FF8A92"/>'+up+lo+'</g>')
    def eyes(f): return f(-56)+f(56)
    P['eyes_open'] = ((-90,-350,180,70), (0,-215), '', eyes(lambda x: f'<ellipse cx="{x}" cy="-312" rx="19" ry="23" fill="#2B1B22"/><ellipse cx="{x}" cy="-303" rx="13" ry="11" fill="{p["eye"]}"/><circle cx="{x-6}" cy="-321" r="8" fill="#fff"/><circle cx="{x+7}" cy="-304" r="3.6" fill="#fff"/>'))
    P['eyes_closed'] = ((-90,-350,180,70), (0,-215), '', eyes(lambda x: f'<path d="M{x-20} -312Q{x} -296 {x+20} -312" stroke="#2B1B22" stroke-width="8" fill="none" stroke-linecap="round"/>'))
    P['eyes_happy'] = ((-90,-350,180,70), (0,-215), '', eyes(lambda x: f'<path d="M{x-20} -304Q{x} -334 {x+20} -304" stroke="#2B1B22" stroke-width="8" fill="none" stroke-linecap="round"/>'))
    P['brows'] = ((-95,-375,190,45), (0,-215), '', f'<path d="M-76 -342Q-58 -354 -40 -360M76 -342Q58 -354 40 -360" stroke="{p["hair2"]}" stroke-width="7" fill="none" stroke-linecap="round"/>')
    for side, s in (('l',-1),('r',1)):
        P['ear_'+side] = (((112 if s>0 else -172),-325,60,70), (128*s,-290), F, f'<ellipse cx="{136*s}" cy="-290" rx="21" ry="26" fill="url(#f)"/><path d="M{132*s} -302Q{150*s} -292 {136*s} -278" stroke="{p["skin2"]}" stroke-width="6" stroke-linecap="round" fill="none"/>')
    return P

def hospital():
    d = ('<linearGradient id="w" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#D8F0E6"/><stop offset="1" stop-color="#BDE3D8"/></linearGradient>'
         '<linearGradient id="fl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#EFE3D3"/><stop offset="1" stop-color="#DCC9B2"/></linearGradient>'
         '<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8FD3EE"/><stop offset="1" stop-color="#D9F3F5"/></linearGradient>')
    b = '<rect x="-380" y="-200" width="2040" height="720" fill="url(#w)"/><rect x="-380" y="330" width="2040" height="170" fill="#fff" opacity=".45"/><rect x="-380" y="322" width="2040" height="12" fill="#F7B955"/>'
    b += '<rect x="-380" y="500" width="2040" height="420" fill="url(#fl)"/><rect x="-380" y="486" width="2040" height="20" fill="#fff"/>'
    b += '<rect x="190" y="50" width="230" height="220" rx="24" fill="#fff"/><rect x="208" y="68" width="194" height="184" rx="12" fill="url(#sky)"/><circle cx="360" cy="112" r="24" fill="#FFE07A"/><path d="M208 220Q260 180 310 212Q360 188 402 210V240Q402 252 390 252H220Q208 252 208 240Z" fill="#9BD08A"/><rect x="299" y="68" width="11" height="184" fill="#fff"/>'
    # Bilder und Regal mit Teddy
    b += '<rect x="880" y="60" width="130" height="150" rx="14" fill="#fff"/><path d="M945 165C893 130 914 90 945 116C976 90 997 130 945 165Z" fill="#F2656B"/><path d="M905 188H985" stroke="#D5E6E0" stroke-width="8" stroke-linecap="round"/>'
    b += '<rect x="1070" y="262" width="270" height="18" rx="9" fill="#B4764A"/><g fill="#C98B5E"><circle cx="1122" cy="172" r="13"/><circle cx="1166" cy="172" r="13"/><circle cx="1144" cy="194" r="32"/><ellipse cx="1144" cy="240" rx="34" ry="26"/></g><ellipse cx="1144" cy="203" rx="14" ry="10" fill="#F9DDB9"/><circle cx="1133" cy="188" r="4" fill="#4B2E2A"/><circle cx="1155" cy="188" r="4" fill="#4B2E2A"/><circle cx="1144" cy="199" r="4" fill="#4B2E2A"/>'
    b += '<rect x="1212" y="206" width="40" height="56" rx="9" fill="#8CCFC4"/><rect x="1218" y="192" width="28" height="18" rx="5" fill="#fff"/><rect x="1266" y="220" width="46" height="42" rx="9" fill="#F7B955"/><rect x="1270" y="206" width="38" height="17" rx="5" fill="#fff"/>'
    # Liege
    b += '<ellipse cx="640" cy="706" rx="420" ry="26" fill="#5A3A28" opacity=".15"/><path d="M340 610V700M940 610V700" stroke="#B9C8CF" stroke-width="22" stroke-linecap="round"/><rect x="270" y="560" width="740" height="62" rx="28" fill="#6BB8AE"/><rect x="270" y="548" width="740" height="44" rx="22" fill="#fff"/><path d="M300 592H980" stroke="#D5E6E0" stroke-width="5"/>'
    write('hospital', BGBOX, d, b, .75)

def dentist():
    d = ('<linearGradient id="w" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#D9E8FB"/><stop offset="1" stop-color="#C3D8F4"/></linearGradient>'
         '<linearGradient id="c" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8FA9E3"/><stop offset="1" stop-color="#6F8BD0"/></linearGradient>')
    b = '<rect x="-380" y="-200" width="2040" height="1120" fill="url(#w)"/>'
    for i in range(-5, 24):
        for j in range(-2, 9):
            b += f'<circle cx="{i*80+(j%2)*40}" cy="{j*78}" r="7" fill="#fff" opacity=".5"/>'
    b += '<rect x="-380" y="600" width="2040" height="320" fill="#EADFCF"/><rect x="-380" y="588" width="2040" height="18" fill="#fff"/>'
    # Zahnbild und Lampe
    b += '<rect x="1030" y="60" width="190" height="190" rx="22" fill="#fff"/><path d="M1125 100C1150 82 1186 92 1184 130C1182 164 1168 166 1162 200C1156 224 1142 222 1140 198C1138 178 1112 178 1110 198C1108 222 1094 224 1088 200C1082 166 1068 164 1066 130C1064 92 1100 82 1125 100Z" fill="#EAF4FF" stroke="#9DBBEB" stroke-width="6"/><circle cx="1107" cy="138" r="6" fill="#4B5A86"/><circle cx="1143" cy="138" r="6" fill="#4B5A86"/><path d="M1111 154Q1125 168 1139 154" stroke="#4B5A86" stroke-width="5" fill="none" stroke-linecap="round"/>'
    b += '<path d="M250 -200V20L330 70" stroke="#B9C6DA" stroke-width="18" fill="none" stroke-linejoin="round"/><path d="M276 70C296 22 384 22 404 70Z" fill="#fff"/><rect x="266" y="64" width="148" height="20" rx="10" fill="#FFE9A3"/><path d="M280 84L200 330H480L400 84Z" fill="#FFF3C9" opacity=".35"/>'
    # Stuhl
    b += '<rect x="330" y="20" width="620" height="800" rx="150" fill="url(#c)"/><rect x="380" y="64" width="520" height="700" rx="120" fill="#A9BEEC"/><rect x="190" y="600" width="170" height="70" rx="35" fill="url(#c)"/><rect x="920" y="600" width="170" height="70" rx="35" fill="url(#c)"/>'
    write('dentist', BGBOX, d, b, .75)

def props3():
    gl = '<linearGradient id="g" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#E9F5FB"/><stop offset=".5" stop-color="#fff"/><stop offset="1" stop-color="#D3E6F0"/></linearGradient>'
    # Flaeschchen: Sauger im Ursprung, Flasche nach unten
    write('bottle', (-60,-20,120,240), gl, '<path d="M-12 26C-12 4 -10 -10 0 -10C10 -10 12 4 12 26Z" fill="#F2B28C"/><path d="M-34 46C-34 28 -18 22 0 22C18 22 34 28 34 46Z" fill="#F2B28C"/><rect x="-42" y="42" width="84" height="28" rx="10" fill="#5DBBB2"/><rect x="-46" y="70" width="92" height="142" rx="26" fill="url(#g)" stroke="#BCD6E2" stroke-width="4"/>')
    write('milk', (-60,-20,120,240), '', '<path d="M-38 104H38V186Q38 204 20 204H-20Q-38 204 -38 186Z" fill="#FFF1D6"/><path d="M-38 104H38" stroke="#F0DDB8" stroke-width="5"/>')
    write('stetho', (-80,-130,160,190), '', '<path d="M0 6C0 -40 -52 -30 -52 -84M0 6C0 -40 52 -30 52 -84" stroke="#5B6C9E" stroke-width="12" fill="none" stroke-linecap="round"/><path d="M-52 -84L-38 -112M52 -84L38 -112" stroke="#B9C6DA" stroke-width="10" stroke-linecap="round"/><circle cx="0" cy="14" r="38" fill="#B9C6DA"/><circle cx="0" cy="14" r="29" fill="#EAF0F8"/><path d="M0 29C-22 13 -11 -5 0 5C11 -5 22 13 0 29Z" fill="#F2656B"/>')
    write('thermo', (-50,-130,100,260), '', '<rect x="-24" y="-118" width="48" height="190" rx="24" fill="#fff" stroke="#B9C6DA" stroke-width="5"/><circle cy="82" r="36" fill="#fff" stroke="#B9C6DA" stroke-width="5"/><circle cy="82" r="25" fill="#F2656B"/><rect x="-8" y="30" width="16" height="50" fill="#F2656B"/>' + ''.join(f'<path d="M10 {y}H20" stroke="#B9C6DA" stroke-width="4" stroke-linecap="round"/>' for y in (-90,-66,-42,-18,6)))
    write('mercury', (-10,-90,20,120), '', '<path d="M-8 30V-80Q-8 -88 0 -88Q8 -88 8 -80V30Z" fill="#F2656B"/>')
    write('spoon', (-60,-34,230,68), '', '<path d="M40 0H150" stroke="#B9C6DA" stroke-width="15" stroke-linecap="round"/><ellipse cx="0" cy="0" rx="48" ry="29" fill="#CBD6E6"/><ellipse cx="0" cy="-3" rx="39" ry="20" fill="#F2917E"/><ellipse cx="-12" cy="-9" rx="11" ry="5" fill="#fff" opacity=".6"/>')
    write('toothbrush', (-60,-40,270,90), '', '<rect x="-46" y="-12" width="250" height="26" rx="13" fill="#5DBBB2"/><rect x="110" y="-12" width="94" height="26" rx="13" fill="#3A948C"/>' + ''.join(f'<rect x="{x}" y="-34" width="13" height="26" rx="5" fill="{("#fff","#A9D3EC")[i%2]}"/>' for i,x in enumerate(range(-42,34,13))) + '<path d="M-38 -34C-34 -46 26 -46 30 -34Z" fill="#fff"/>')
    write('cup', (-60,-70,120,140), gl, '<path d="M-46 -52H46L36 48Q35 58 24 58H-24Q-35 58 -36 48Z" fill="#7FB7EE"/><ellipse cy="-52" rx="46" ry="12" fill="#CFE9FA"/><path d="M0 28C-26 10 -13 -12 0 1C13 -12 26 10 0 28Z" fill="#fff"/>')
    write('germ', (-32,-32,64,64), '', '<path d="M0 -25V-31M-19 -17L-25 -22M19 -17L25 -22M-24 4H-31M24 4H31M-15 20L-19 27M15 20L19 27" stroke="#6FA446" stroke-width="6" stroke-linecap="round"/><circle r="23" fill="#9CCB5C"/><circle cx="-8" cy="-4" r="5" fill="#fff"/><circle cx="8" cy="-4" r="5" fill="#fff"/><circle cx="-7" cy="-3" r="2.6" fill="#33222B"/><circle cx="9" cy="-3" r="2.6" fill="#33222B"/><path d="M-8 8Q0 15 8 8" stroke="#33222B" stroke-width="3" fill="none" stroke-linecap="round"/>')
    write('icon_tooth', (-70,-70,140,140), '', '<path d="M0 -40C20 -56 54 -48 52 -12C50 20 38 22 32 48C26 66 14 62 12 42C10 24 -10 24 -12 42C-14 62 -26 66 -32 48C-38 22 -50 20 -52 -12C-54 -48 -20 -56 0 -40Z" fill="#fff" stroke="#8FA9E3" stroke-width="7"/><circle cx="-15" cy="-10" r="5" fill="#4B5A86"/><circle cx="15" cy="-10" r="5" fill="#4B5A86"/><path d="M-11 5Q0 16 11 5" stroke="#4B5A86" stroke-width="5" fill="none" stroke-linecap="round"/>')
    big = '<radialGradient id="u" cx=".4" cy=".35" r=".7"><stop offset="0" stop-color="#fff" stop-opacity=".2"/><stop offset=".65" stop-color="#BDE6F8" stop-opacity=".4"/><stop offset=".88" stop-color="#F3B7DC" stop-opacity=".6"/><stop offset="1" stop-color="#fff" stop-opacity=".95"/></radialGradient>'
    write('bubble_big', (-70,-70,140,140), big, '<circle r="64" fill="url(#u)" stroke="#8CC9E8" stroke-width="4"/><ellipse cx="-24" cy="-28" rx="15" ry="10" fill="#fff" transform="rotate(-35 -24 -28)"/><circle cx="26" cy="28" r="6" fill="#fff" opacity=".8"/>')

# --- Verkleiden ------------------------------------------------------------
# Alles in Figurenmassen, damit es ohne Umrechnen passt. Kleider gibt es fuer Tiere (a) und Babys (b).
HAT_BOX, FACE_BOX, BODY_BOX = (-190,-620,380,320), (-130,-375,260,120), (-180,-250,360,250)
SHIRT = {
 'a': 'M0 -228C60 -228 98 -182 113 -114C118 -92 118 -78 115 -64Q0 -30 -115 -64C-118 -78 -118 -92 -113 -114C-98 -182 -60 -228 0 -228Z',
 'b': 'M0 -224C24 -224 42 -216 54 -204C98 -204 130 -164 134 -119L88 -103C92 -88 97 -76 95 -62Q0 -34 -95 -62C-97 -76 -92 -88 -88 -103L-134 -119C-130 -164 -98 -204 -54 -204C-42 -216 -24 -224 0 -224Z'}
NECK = {'a': 'M-72 -214Q0 -166 72 -214', 'b': 'M-52 -212Q0 -176 52 -212'}

def star(x, y, r, c, turn=0):
    pts = [(x+(r if i % 2 == 0 else r*.48)*math.sin(math.pi*i/5+turn), y-(r if i % 2 == 0 else r*.48)*math.cos(math.pi*i/5+turn)) for i in range(10)]
    return f'<path d="M{"L".join(f"{a:.1f} {b:.1f}" for a, b in pts)}Z" fill="{c}" stroke="{c}" stroke-width="{r*.22:.1f}" stroke-linejoin="round"/>'

def shirt(v, a, b, inside, neck, over=''):
    g = grad('k', a, a, b, .45, .3, .85) + f'<clipPath id="kc"><path d="{SHIRT[v]}"/></clipPath>'
    cuffs = '' if v == 'a' else ''.join(f'<path d="M{86*s} -108L{131*s} -124" stroke="{neck}" stroke-width="13" stroke-linecap="round"/>' for s in (-1,1))
    hem = 'M-109 -68Q0 -36 109 -68' if v == 'a' else 'M-89 -66Q0 -40 89 -66'
    return g, (f'<path d="{SHIRT[v]}" fill="url(#k)"/><g clip-path="url(#kc)">{inside}</g>'
               f'<path d="{hem}" stroke="{neck}" stroke-width="13" stroke-linecap="round" fill="none"/>{cuffs}<path d="{NECK[v]}" stroke="{neck}" stroke-width="20" stroke-linecap="round" fill="none"/>{over}')

def clothes():
    heart = lambda x, y, k, c: f'<path transform="translate({x} {y}) scale({k})" d="M0 26C-48 -6 -26 -40 0 -16C26 -40 48 -6 0 26Z" fill="{c}"/>'
    for v in 'ab':
        stripes = ''.join(f'<path d="M-150 {y}Q0 {y+34} 150 {y}" stroke="#FFF6EA" stroke-width="15" fill="none"/>' for y in (-196,-160,-124,-88))
        write('kleid_pulli_'+v, BODY_BOX, *shirt(v, '#F0776C', '#D9534F', stripes, '#D9534F', heart(0,-118,.95,'#FFD35C')))
        sterne = ''.join(star(x, y, r, '#FFE07A', t) for x,y,r,t in ((-66,-150,12,.2),(62,-164,10,-.2),(-34,-88,11,.4),(40,-98,13,0),(88,-104,9,.3),(-92,-98,9,0),(-108,-140,8,.3),(108,-142,8,0)))
        knopf = ''.join(f'<circle cx="0" cy="{y}" r="7" fill="#FFF6EA"/>' for y in (-152,-118,-84))
        write('kleid_pyjama_'+v, BODY_BOX, *shirt(v, '#7D93DE', '#5A6FC0', sterne, '#C9D5FA', knopf))
        w = 158 if v == 'a' else 146
        tull = ''.join(f'<path d="M-{w-i*16} {-46-i*17}' + ''.join(f'q{(2*(w-i*16))/14:.1f} {22 if j % 2 == 0 else 22} {(2*(w-i*16))/7:.1f} 0' for j in range(7)) + f'L{70-i*4} {-112-i*4}H-{70-i*4}Z" fill="{c}"/>' for i, c in enumerate(('#F48FB9','#F9AFCB','#FCCFE0')))
        write('kleid_tutu_'+v, BODY_BOX, *shirt(v, '#F7A1C4', '#EC7BA9', '', '#FCCFE0', tull + '<path d="M-74 -112Q0 -94 74 -112" stroke="#FFD35C" stroke-width="12" stroke-linecap="round" fill="none"/>' + star(0,-108,17,'#FFD35C')))
        g, b = shirt(v, '#5C9BE6', '#3C78C6', '', '#E4483F', '')
        write('kleid_held_'+v, BODY_BOX, g, b + '<circle cx="0" cy="-122" r="32" fill="#FFD35C"/>' + star(0,-121,22,'#E4483F') + '<circle cx="0" cy="-190" r="13" fill="#FFD35C"/>')
        tasche = ''.join(f'<path d="M{x-22} -104H{x+22}V-84Q{x+22} -74 {x+12} -74H{x-12}Q{x-22} -74 {x-22} -84Z" fill="#F3B42E"/>' for x in (-52,52))
        write('kleid_regen_'+v, BODY_BOX, *shirt(v, '#FFDB57', '#F3B93A', tasche + '<path d="M0 -200V-40" stroke="#E2A026" stroke-width="5"/>', '#F3B42E', ''.join(f'<circle cx="13" cy="{y}" r="8" fill="#4FA8D8"/>' for y in (-152,-120,-88))))
    write('kleid_held_hinten', (-200,-250,400,260), grad('u','#F0625A','#E4483F','#BE302B',.5,.2,.9), '<path d="M-58 -222C-120 -190 -168 -90 -178 -14Q-134 8 -92 -12Q-46 8 0 -12Q46 8 92 -12Q134 8 178 -14C168 -90 120 -190 58 -222Z" fill="url(#u)"/>')
    # Hosen: die Fuesse bleiben frei. Beim Tier sind es kurze Hosen ueber den Vorderbeinen.
    HOSE = {'a': 'M-111 -110Q0 -84 111 -110C121 -84 121 -64 113 -48Q92 -56 72 -50L67 -30Q36 -22 5 -30L0 -42L-5 -30Q-36 -22 -67 -30L-72 -50Q-92 -56 -113 -48C-121 -64 -121 -84 -111 -110Z',
            'b': 'M-92 -104Q0 -80 92 -104C96 -92 94 -84 88 -76C78 -58 74 -36 80 -10C50 -3 26 -4 0 -6C-26 -4 -50 -3 -80 -10C-74 -36 -78 -58 -88 -76C-94 -84 -96 -92 -92 -104Z'}
    def hose(v, a, b, inside, band, over=''):
        g = grad('k', a, a, b, .45, .2, .9) + f'<clipPath id="kc"><path d="{HOSE[v]}"/></clipPath>'
        bund = 'M-108 -104Q0 -78 108 -104' if v == 'a' else 'M-89 -98Q0 -74 89 -98'
        saum = 'M7 -32Q36 -24 65 -32M-7 -32Q-36 -24 -65 -32' if v == 'a' else 'M84 -68Q74 -40 78 -14M-84 -68Q-74 -40 -78 -14'
        return g, f'<path d="{HOSE[v]}" fill="url(#k)"/><g clip-path="url(#kc)">{inside}</g><path d="M0 -84V-{42 if v == "a" else 24}" stroke="{b}" stroke-width="4" stroke-linecap="round"/><path d="{saum}" stroke="{band}" stroke-width="10" stroke-linecap="round" fill="none"/><path d="{bund}" stroke="{band}" stroke-width="14" stroke-linecap="round" fill="none"/>{over}'
    for v in 'ab':
        tasche = '<path d="M-80 -92Q-74 -68 -50 -70L-46 -84M80 -92Q74 -68 50 -70L46 -84" stroke="#F7C873" stroke-width="4" fill="none" stroke-dasharray="7 5" stroke-linecap="round"/>'
        write('hose_jeans_'+v, BODY_BOX, *hose(v, '#6E97D6', '#4870B4', tasche, '#8FB2E6', '<circle cx="0" cy="-85" r="7" fill="#FFD35C"/>'))
        latz = ('<path d="M-46 -172L-58 -214M46 -172L58 -214" stroke="#4C9F4B" stroke-width="16" stroke-linecap="round"/><path d="M-54 -176Q0 -160 54 -176L62 -92Q0 -76 -62 -92Z" fill="#6FC46B" stroke="#4C9F4B" stroke-width="5" stroke-linejoin="round"/>'
                '<circle cx="-44" cy="-166" r="9" fill="#FFD35C"/><circle cx="44" cy="-166" r="9" fill="#FFD35C"/><path d="M-26 -140Q0 -132 26 -140V-116Q26 -106 0 -104Q-26 -106 -26 -116Z" fill="#8BD686" stroke="#4C9F4B" stroke-width="4"/>' + heart(0,-120,.4,'#F2656B'))
        write('hose_latz_'+v, BODY_BOX, *hose(v, '#6FC46B', '#4C9F4B', '', '#4C9F4B', latz))
        ringel = ''.join(f'<path d="M-140 {y}Q0 {y+26} 140 {y}" stroke="#FFF6EA" stroke-width="10" fill="none"/>' for y in (-92,-70,-48,-26))
        write('hose_ringel_'+v, BODY_BOX, *hose(v, '#F58DB4', '#E0659A', ringel, '#E0659A'))
        punkte = ''.join(f'<circle cx="{x}" cy="{y}" r="8" fill="#fff"/>' for x,y in ((-88,-78),(-56,-64),(-26,-52),(24,-52),(56,-64),(88,-78),(-44,-36),(44,-36),(-22,-76),(24,-76),(-62,-22),(62,-22),(-100,-58),(100,-58)))
        write('hose_punkte_'+v, BODY_BOX, *hose(v, '#F9A03F', '#DE7F1F', punkte, '#DE7F1F'))
    gold = '<linearGradient id="q" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFE17A"/><stop offset="1" stop-color="#F2B233"/></linearGradient>'
    write('hut_krone', HAT_BOX, gold, '<path d="M-84 -384L-98 -478L-50 -432L0 -502L50 -432L98 -478L84 -384Q0 -356 -84 -384Z" fill="url(#q)" stroke="#E09E24" stroke-width="6" stroke-linejoin="round"/>'
        + ''.join(f'<circle cx="{x}" cy="{y}" r="12" fill="{c}"/>' for x,y,c in ((-98,-482,'#F2656B'),(0,-506,'#5DBBB2'),(98,-482,'#F2656B'))) + heart(0,-400,.62,'#F2656B') + '<circle cx="-48" cy="-399" r="9" fill="#6CC3E4"/><circle cx="48" cy="-399" r="9" fill="#6CC3E4"/>')
    write('hut_muetze', HAT_BOX, grad('m','#7FD0C4','#5DBBB2','#3A948C',.4,.3,.9)+'<clipPath id="mc"><path d="M-122 -372C-122 -462 -66 -500 0 -500C66 -500 122 -462 122 -372Z"/></clipPath>',
        '<circle cx="0" cy="-514" r="34" fill="#FFF6EA"/><circle cx="-10" cy="-522" r="14" fill="#fff"/><path d="M-122 -372C-122 -462 -66 -500 0 -500C66 -500 122 -462 122 -372Z" fill="url(#m)"/><g clip-path="url(#mc)"><path d="M-130 -424Q0 -456 130 -424" stroke="#FFF6EA" stroke-width="16" fill="none"/></g>'
        '<path d="M-122 -374Q0 -410 122 -374" stroke="#F7B955" stroke-width="42" stroke-linecap="round" fill="none"/>' + ''.join(f'<path d="M{x} {-389-9*(1-(x/110)**2):.0f}V{-365-9*(1-(x/110)**2)-8:.0f}" stroke="#DB972F" stroke-width="5" stroke-linecap="round"/>' for x in range(-108,120,27)))
    write('hut_sonne', HAT_BOX, grad('n','#FFEFC2','#F9DC97','#E8BC66',.45,.3,.8),
        '<ellipse cx="0" cy="-386" rx="172" ry="33" fill="url(#n)" stroke="#E2B45C" stroke-width="4"/><path d="M-88 -392C-90 -462 -52 -492 0 -492C52 -492 90 -462 88 -392Q0 -366 -88 -392Z" fill="url(#n)"/><path d="M-88 -404Q0 -376 88 -404" stroke="#F2656B" stroke-width="20" fill="none"/>'
        + ''.join(f'<circle cx="{62+15*math.cos(a*1.2566):.1f}" cy="{-405+15*math.sin(a*1.2566):.1f}" r="12" fill="#fff"/>' for a in range(5)) + '<circle cx="62" cy="-405" r="10" fill="#FFD35C"/>')
    write('hut_party', HAT_BOX, '<linearGradient id="y" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#B58AE0"/><stop offset="1" stop-color="#8E63C4"/></linearGradient><clipPath id="yc"><path d="M-70 -388L0 -556L70 -388Q0 -364 -70 -388Z"/></clipPath>',
        '<path d="M-70 -388L0 -556L70 -388Q0 -364 -70 -388Z" fill="url(#y)" stroke="#8E63C4" stroke-width="6" stroke-linejoin="round"/><g clip-path="url(#yc)">' + ''.join(f'<circle cx="{x}" cy="{y}" r="11" fill="{c}"/>' for x,y,c in ((-30,-402,'#FFD35C'),(24,-410,'#8CE0D4'),(-8,-444,'#F7A1C4'),(22,-468,'#FFD35C'),(-10,-496,'#8CE0D4'),(52,-388,'#F7A1C4'),(-58,-384,'#F7A1C4'))) + '</g>'
        '<path d="M-68 -386Q0 -362 68 -386" stroke="#FFF6EA" stroke-width="15" stroke-linecap="round" fill="none"/>' + ''.join(f'<circle cx="{17*math.cos(a*.9):.0f}" cy="{-562+17*math.sin(a*.9):.0f}" r="13" fill="{("#FFD35C","#F7A1C4","#8CE0D4")[a%3]}"/>' for a in range(7)))
    write('hut_feuer', HAT_BOX, grad('v','#F2736B','#E4483F','#B92F2A',.4,.3,.9)+gold,
        '<path d="M-104 -384C-106 -466 -58 -500 0 -500C58 -500 106 -466 104 -384Z" fill="url(#v)"/><path d="M0 -508V-400M-54 -484Q-66 -440 -66 -396M54 -484Q66 -440 66 -396" stroke="#B92F2A" stroke-width="9" stroke-linecap="round" fill="none"/><path d="M-146 -372Q-120 -400 0 -400Q120 -400 146 -372Q0 -346 -146 -372Z" fill="#D63D35" stroke="#B92F2A" stroke-width="5" stroke-linejoin="round"/>'
        '<path d="M0 -482C22 -470 36 -468 40 -468C42 -430 26 -402 0 -390C-26 -402 -42 -430 -40 -468C-36 -468 -22 -470 0 -482Z" fill="url(#q)" stroke="#E09E24" stroke-width="5"/><path d="M0 -462C18 -442 20 -430 14 -418Q0 -404 -14 -418C-20 -430 -8 -436 0 -462Z" fill="#E4483F"/>')
    def frame(shape): return '<path d="M-24 -320Q0 -332 24 -320" stroke="#EC5E94" stroke-width="10" fill="none" stroke-linecap="round"/>' + shape
    st = ''
    for x in (-58,58):
        st += star(x,-314,46,'#EC5E94') + star(x,-313,31,'#FFC9DE')
    write('brille_stern', FACE_BOX, '', frame('').replace('#EC5E94','#EC5E94') + st.replace('fill="#FFC9DE"','fill="#FFC9DE" opacity=".45"'))
    write('brille_rund', FACE_BOX, '', '<path d="M-20 -318Q0 -332 20 -318M-94 -320L-122 -328M94 -320L122 -328" stroke="#3C78C6" stroke-width="9" fill="none" stroke-linecap="round"/>'
        + ''.join(f'<circle cx="{x}" cy="-314" r="37" fill="#D9F1FF" fill-opacity=".38" stroke="#3C78C6" stroke-width="10"/><path d="M{x-20} -326Q{x-14} -338 {x-2} -340" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none"/>' for x in (-57,57)))
    write('icon_kleid', (-80,-80,160,160), '', '<path d="M-26 -46Q0 -22 26 -46L64 -24L48 12L34 6V52Q0 62 -34 52V6L-48 12L-64 -24Z" fill="#F0776C" stroke="#F0776C" stroke-width="10" stroke-linejoin="round"/><path d="M-26 -46Q0 -22 26 -46" stroke="#FFF6EA" stroke-width="9" fill="none" stroke-linecap="round"/><path d="M-36 14Q0 26 36 14M-36 36Q0 48 36 36" stroke="#FFF6EA" stroke-width="9" fill="none"/>')
    write('icon_fertig', (-80,-80,160,160), '', '<path d="M-40 4L-12 34L42 -32" stroke="#58B26A" stroke-width="24" stroke-linecap="round" stroke-linejoin="round" fill="none"/>')

def park_props():
    """Spielplatz: Busch, Klangspiel, Schaukel und die Symbole dafuer."""
    g = grad('k','#A3D989','#7FC572','#5DA65A',.4,.25,.9)
    busch = ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#k)"/>' for x,y,r in ((-108,40,62),(108,40,62),(-62,-34,70),(62,-34,70),(0,-62,72),(0,40,92),(-60,58,66),(60,58,66)))
    blueten = ''.join(''.join(f'<circle cx="{x+9*math.cos(a*1.2566):.1f}" cy="{y+9*math.sin(a*1.2566):.1f}" r="7.5" fill="{c}"/>' for a in range(5)) + f'<circle cx="{x}" cy="{y}" r="6" fill="#F2A03D"/>' for x,y,c in ((-92,20,'#fff'),(-28,-60,'#F7A1C4'),(56,-16,'#fff'),(108,50,'#F7A1C4'),(-24,48,'#FFE07A'),(34,-96,'#FFE07A')))
    write('busch', (-180,-140,360,280), g, '<ellipse cx="0" cy="118" rx="160" ry="18" fill="#3E7A3E" opacity=".25"/>' + busch + blueten)
    for i, (c, d) in enumerate((('#F2656B','#CF4450'),('#F7923B','#D9731E'),('#FFD34D','#E2AE22'),('#6FC46B','#4C9F4B'),('#5AB4E8','#3688C0'),('#A583DE','#7F5CBC'))):
        h = 250 - i*22
        write(f'klang{i}', (-70,-135,140,270), f'<linearGradient id="k" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="{c}"/><stop offset="1" stop-color="{d}"/></linearGradient>',
            f'<rect x="-58" y="{-h/2+6}" width="116" height="{h}" rx="28" fill="#5A3A28" opacity=".25"/><rect x="-58" y="{-h/2}" width="116" height="{h}" rx="28" fill="url(#k)"/><rect x="-44" y="{-h/2+14}" width="16" height="{h-60}" rx="8" fill="#fff" opacity=".35"/>'
            + ''.join(f'<circle cx="0" cy="{y}" r="9" fill="#FFF6EA" stroke="{d}" stroke-width="4"/>' for y in (-h/2+24, h/2-24)))
    write('note', (-34,-40,68,80), '', '<path d="M-8 22V-26L20 -32V14" stroke="#7F5CBC" stroke-width="8" fill="none" stroke-linejoin="round"/><ellipse cx="-17" cy="23" rx="13" ry="10" fill="#7F5CBC"/><ellipse cx="11" cy="15" rx="13" ry="10" fill="#7F5CBC"/>')
    holz = '<linearGradient id="h" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F7A090"/><stop offset="1" stop-color="#E4705D"/></linearGradient>'
    write('schaukel', (-420,-60,840,740), holz, '<ellipse cx="0" cy="650" rx="380" ry="20" fill="#3E7A3E" opacity=".22"/><path d="M-250 0L-370 650M-250 0L-215 650M250 0L370 650M250 0L215 650" stroke="#5DBBB2" stroke-width="26" stroke-linecap="round"/><path d="M-336 460H-226M336 460H226" stroke="#3A948C" stroke-width="16" stroke-linecap="round"/><rect x="-290" y="-20" width="580" height="38" rx="19" fill="url(#h)"/><circle cx="-110" cy="6" r="13" fill="#FFD35C"/><circle cx="110" cy="6" r="13" fill="#FFD35C"/>')
    write('sitz', (-140,-24,280,48), '', '<rect x="-128" y="-14" width="256" height="30" rx="14" fill="#B4764A"/><rect x="-128" y="-14" width="256" height="14" rx="7" fill="#D09462"/>')
    write('icon_park', (-80,-80,160,160), '', '<path d="M-34 -30V56M-8 -30V56M-34 -6H-8M-34 16H-8M-34 38H-8" stroke="#5DBBB2" stroke-width="10" stroke-linecap="round"/><path d="M-10 -32C20 -30 16 44 62 50" stroke="#F2656B" stroke-width="22" stroke-linecap="round" fill="none"/><path d="M-46 -34L-21 -58L4 -34Z" fill="#FFD35C" stroke="#FFD35C" stroke-width="8" stroke-linejoin="round"/>')
    write('icon_peek', (-80,-80,160,160), g.replace('"k"','"k"'), '<circle cx="0" cy="-14" r="36" fill="#F9C98A"/><circle cx="-13" cy="-20" r="6" fill="#33222B"/><circle cx="13" cy="-20" r="6" fill="#33222B"/>' + ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#k)"/>' for x,y,r in ((-38,24,24),(38,24,24),(-14,18,22),(16,18,22),(0,36,24))))
    write('icon_music', (-80,-80,160,160), '', ''.join(f'<rect x="{-58+i*24}" y="{-46+i*7}" width="20" height="{92-i*14}" rx="8" fill="{c}"/>' for i, c in enumerate(('#F2656B','#F7923B','#FFD34D','#6FC46B','#5AB4E8'))))
    write('icon_swing', (-80,-80,160,160), '', '<path d="M-44 -46L-60 54M44 -46L60 54" stroke="#5DBBB2" stroke-width="10" stroke-linecap="round"/><path d="M-52 -48H52" stroke="#F2656B" stroke-width="13" stroke-linecap="round"/><path d="M-18 -44L-8 24M22 -44L32 18" stroke="#B4764A" stroke-width="6"/><path d="M-16 26L40 18" stroke="#B4764A" stroke-width="13" stroke-linecap="round"/>')

def potty_props():
    g = '<linearGradient id="p" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8FE0D2"/><stop offset="1" stop-color="#4FB5A8"/></linearGradient>'
    write('topf_hinten', (-130,-110,260,220), g, '<path d="M-86 -44C-84 -108 84 -108 86 -44Z" fill="#4FB5A8"/><ellipse cx="0" cy="-42" rx="104" ry="26" fill="#6CCDBF"/><ellipse cx="0" cy="-42" rx="76" ry="16" fill="#3A948C"/>')
    write('topf', (-130,-110,260,220), g, '<path d="M-104 -44C-60 -18 60 -18 104 -44C108 -24 98 -12 86 -6C84 40 74 70 62 80H-62C-74 70 -84 40 -86 -6C-98 -12 -108 -24 -104 -44Z" fill="url(#p)"/><rect x="-82" y="72" width="164" height="20" rx="10" fill="#4FB5A8"/><path d="M-94 -32C-54 -10 54 -10 94 -32" stroke="#C5F3EA" stroke-width="9" stroke-linecap="round" fill="none"/>'
        '<circle cx="-26" cy="22" r="7" fill="#2F5F5A"/><circle cx="26" cy="22" r="7" fill="#2F5F5A"/><path d="M-14 36Q0 50 14 36" stroke="#2F5F5A" stroke-width="6" stroke-linecap="round" fill="none"/><ellipse cx="-46" cy="36" rx="11" ry="7" fill="#F58F86" opacity=".7"/><ellipse cx="46" cy="36" rx="11" ry="7" fill="#F58F86" opacity=".7"/>')
    write('seife', (-60,-100,120,200), '<linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F9AFCB"/><stop offset="1" stop-color="#EC7BA9"/></linearGradient>',
        '<path d="M0 -40V-72H-34" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round" fill="none"/><rect x="-22" y="-50" width="44" height="22" rx="7" fill="#fff"/><rect x="-46" y="-32" width="92" height="118" rx="26" fill="url(#s)"/><circle cx="-10" cy="26" r="17" fill="#fff" opacity=".85"/><circle cx="16" cy="10" r="11" fill="#fff" opacity=".85"/><circle cx="14" cy="42" r="8" fill="#fff" opacity=".85"/>')

def pet_props():
    """Futter, Spielzeug und Fellbueschel fuer Kaetzchen und Haeschen."""
    fisch = lambda x, y, k, w, a, b: (f'<g transform="translate({x} {y}) rotate({w}) scale({k})"><path d="M34 0L66 -24Q58 0 66 24Z" fill="{b}" stroke="{b}" stroke-width="6" stroke-linejoin="round"/><ellipse rx="46" ry="26" fill="{a}"/>'
        f'<path d="M-6 -22Q6 0 -6 22" stroke="{b}" stroke-width="5" fill="none" stroke-linecap="round"/><path d="M12 -9Q18 0 12 9" stroke="{b}" stroke-width="4" fill="none" stroke-linecap="round"/><circle cx="-26" cy="-6" r="5" fill="#33222B"/></g>')
    write('food_cat', (-115,-110,230,220), '', fisch(-30,-38,.85,-24,'#8CC9E8','#5FA6D0') + fisch(34,-34,.85,200,'#F7A090','#DB7766') + '<path d="M-74 -18C-50 2 50 2 74 -18C66 -32 40 -34 20 -26C0 -36 -20 -34 -34 -26C-50 -32 -66 -30 -74 -18Z" fill="#C98046"/>')
    karotte = lambda x, y, k, w: (f'<g transform="translate({x} {y}) rotate({w}) scale({k})"><path d="M0 -34C-8 -58 -26 -66 -30 -62C-26 -48 -12 -38 0 -34C-4 -62 4 -74 8 -72C14 -62 8 -44 0 -34C10 -54 28 -58 30 -54C26 -42 12 -34 0 -34Z" fill="#6FB36B" stroke="#6FB36B" stroke-width="7" stroke-linejoin="round"/>'
        '<path d="M-24 -28C-24 -42 24 -42 24 -28C24 4 10 48 0 56C-10 48 -24 4 -24 -28Z" fill="#F7923B"/><path d="M-22 -14H-8M20 0H8M-14 16H-4" stroke="#D9701E" stroke-width="5" stroke-linecap="round"/></g>')
    write('food_bunny', (-115,-110,230,220), '', karotte(-34,-30,.72,-62) + karotte(34,-30,.72,64) + karotte(0,-46,.78,8) + '<path d="M-72 -18Q0 8 72 -18Q40 -30 0 -22Q-40 -30 -72 -18Z" fill="#7FC07A"/>')
    write('karotte', (-45,-90,90,160), '', karotte(0,8,1,0))
    write('beet', (-90,-40,180,80), '', '<ellipse cx="0" cy="6" rx="84" ry="28" fill="#8A5A3C"/><ellipse cx="0" cy="0" rx="74" ry="21" fill="#A56F4C"/><path d="M-46 2q8 -8 16 0M18 6q8 -8 16 0M-10 -8q7 -6 14 0" stroke="#8A5A3C" stroke-width="5" fill="none" stroke-linecap="round"/>')
    write('beet_vorn', (-90,-40,180,80), '', '<path d="M-84 6C-60 -4 60 -4 84 6C84 22 46 34 0 34C-46 34 -84 22 -84 6Z" fill="#8A5A3C"/><path d="M-40 14q8 -7 16 0M20 18q8 -7 16 0" stroke="#744A30" stroke-width="5" fill="none" stroke-linecap="round"/>')
    # Federangel: Ursprung an den Federn
    write('feder', (-70,-60,140,150), '', '<path d="M0 -10C-46 4 -58 44 -48 74C-24 66 -2 40 0 -10Z" fill="#F7B955"/><path d="M0 -10C46 4 58 44 48 74C24 66 2 40 0 -10Z" fill="#5DBBB2"/><path d="M0 -14C-22 20 -18 62 0 84C18 62 22 20 0 -14Z" fill="#EC5E94"/><path d="M0 0V66M-10 16L-34 56M10 16L34 56" stroke="#fff" stroke-width="4" stroke-linecap="round" opacity=".7"/><circle cy="-14" r="13" fill="#FFD35C" stroke="#E2A92B" stroke-width="4"/>')
    write('icon_feder', (-80,-80,160,160), '', '<path d="M50 -58Q10 -66 -12 -30" stroke="#B4764A" stroke-width="9" stroke-linecap="round" fill="none"/><g transform="translate(-14 -14) scale(.82) rotate(12)"><path d="M0 -10C-46 4 -58 44 -48 74C-24 66 -2 40 0 -10Z" fill="#F7B955"/><path d="M0 -10C46 4 58 44 48 74C24 66 2 40 0 -10Z" fill="#5DBBB2"/><path d="M0 -14C-22 20 -18 62 0 84C18 62 22 20 0 -14Z" fill="#EC5E94"/><circle cy="-14" r="13" fill="#FFD35C"/></g>')
    src = open(os.path.join(ART, 'tuft.svg')).read() if os.path.exists(os.path.join(ART, 'tuft.svg')) else ''
    for n, a, b in (('cat','#C3CBDD','#8893B0'),('bunny','#FFF6EC','#CDAE95')):
        open(os.path.join(ART, f'tuft_{n}.svg'),'w').write(src.replace('#F3B468',a).replace('#B9692F',b))

def icon_friends():
    d1, b1 = composite(DOGS['karamell']); body = f'<g transform="translate(-26 62) scale(.2)">{b1}</g>'
    P = baby_parts(BABIES['mia']); d2 = ''; b2 = ''
    for k in ('body','collar','ear_l','ear_r','head','eyes_open','nose','mouth_smile'):
        vb, pv, d, b = P[k]
        for g in 'fsh': d = d.replace(f'id="{g}"', f'id="b{k}{g}"'); b = b.replace(f'url(#{g})', f'url(#b{k}{g})')
        d2 += d; b2 += b
    write('icon_friends', (-80,-80,160,160), d1+d2, body + f'<g transform="translate(30 66) scale(.2)">{b2}</g>')

def composite(p, extra=''):
    P = dog_parts(p); defs = ''; body = ''
    for k in ORDER:
        vb, pv, d, b = P[k]
        # eindeutige Verlaufsnamen je Teil
        for g in 'flecg': d = d.replace(f'id="{g}"', f'id="{k}{g}"'); b = b.replace(f'url(#{g})', f'url(#{k}{g})')
        defs += d; body += b
    return defs, body + extra

def main():
    os.makedirs(ART, exist_ok=True)
    name = 'karamell'
    if '--dog' in sys.argv: name = sys.argv[sys.argv.index('--dog')+1]
    meta = {}
    for k, (vb, pv, d, b) in dog_parts(DOGS[name]).items():
        write('dog_'+k, vb, d, b); meta[k] = dict(x=vb[0], y=vb[1], w=vb[2], h=vb[3], px=pv[0], py=pv[1])
    json.dump(meta, open(os.path.join(ART,'dog.json'),'w'), indent=1)
    for n, p in PETS.items():
        meta = {}
        for k, (vb, pv, d, b) in dog_parts(p).items():
            write(f'{n}_{k}', vb, d, b); meta[k] = dict(x=vb[0], y=vb[1], w=vb[2], h=vb[3], px=pv[0], py=pv[1])
        json.dump(meta, open(os.path.join(ART, n+'.json'),'w'), indent=1)
    room(); bathroom(); garden(); bedroom(); props(); props2(); pet_props(); park_props(); potty_props(); hospital(); dentist(); props3(); clothes(); icon_friends()
    for n, p in BABIES.items():
        meta = {}
        for k, (vb, pv, d, b) in baby_parts(p).items():
            write(f'{n}_{k}', vb, d, b); meta[k] = dict(x=vb[0], y=vb[1], w=vb[2], h=vb[3], px=pv[0], py=pv[1])
        json.dump(meta, open(os.path.join(ART, n+'.json'),'w'), indent=1)
    # App-Symbol
    d, b = composite(DOGS[name])
    bg = '<linearGradient id="ib" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#9BDCD2"/><stop offset="1" stop-color="#5DB5AB"/></linearGradient>'
    write('icon', (-215,-505,430,430), d+bg, '<rect x="-215" y="-505" width="430" height="430" fill="url(#ib)"/>'+b, 512/430)
    write('icon_fg', (-330,-640,660,660), d, f'<g transform="translate(0 -20)">{b}</g>', 432/660)
    write('icon_bg', (0,0,432,432), bg, '<rect width="432" height="432" fill="url(#ib)"/>')
    write('splash', (-230,-470,460,480), d, b)
    if '--drafts' in sys.argv:
        out = sys.argv[sys.argv.index('--drafts')+1]
        for n, p in DOGS.items():
            d, b = composite(p)
            open(os.path.join(out, n+'.svg'),'w').write(svg((-230,-480,460,500), d, b))
main()
