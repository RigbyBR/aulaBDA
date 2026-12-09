# -*- coding: utf-8 -*-
# Gera o DER conceitual (notação de Chen) e o modelo físico do projeto Estacionamento.
# Uso:  python gerar_diagramas.py   (precisa de matplotlib)  -> cria DER_conceitual.* e Modelo_fisico.*
import sys, os
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Polygon, Circle, FancyBboxPatch

plt.rcParams['font.family'] = 'DejaVu Sans'
OUT = sys.argv[1] if len(sys.argv) > 1 else '.'
U = 0.5                      # polegadas por unidade
BLUE, LBLUE, YEL = '#2F5597', '#EAF2FB', '#FFF2CC'

def save(fig, name):
    for ext, kw in (('png', dict(dpi=200)), ('pdf', {}), ('svg', {})):
        fig.savefig(os.path.join(OUT, f'{name}.{ext}'), bbox_inches='tight', pad_inches=0.15, facecolor='white', **kw)
    plt.close(fig)

# =====================================================================  DER CONCEITUAL
def der():
    XW, YH = 27.8, 19.4
    fig, ax = plt.subplots(figsize=(XW*U, YH*U)); ax.set_xlim(0, XW); ax.set_ylim(0, YH); ax.axis('off'); ax.set_aspect('equal')
    def line(p, q, z=1, lw=1.5): ax.plot([p[0], q[0]], [p[1], q[1]], color='black', lw=lw, zorder=z, solid_capstyle='butt')
    def entity(cx, cy, w, h, name):
        ax.add_patch(Rectangle((cx-w/2, cy-h/2), w, h, fc=LBLUE, ec=BLUE, lw=1.8, zorder=2))
        ax.text(cx, cy, name, ha='center', va='center', fontsize=11.5, fontweight='bold', zorder=3)
    def diamond(cx, cy, w, h, name):
        ax.add_patch(Polygon([(cx-w/2, cy), (cx, cy+h/2), (cx+w/2, cy), (cx, cy-h/2)], fc=YEL, ec='black', lw=1.4, zorder=3))
        ax.text(cx, cy, name, ha='center', va='center', fontsize=10.5, fontweight='bold', zorder=4)
    def card(x, y, t, ha='left'):
        ax.text(x, y, t, ha=ha, va='center', fontsize=10.5, fontweight='bold', zorder=5, bbox=dict(fc='white', ec='none', pad=0.6))
    def comb(cx, cy, w, h, attrs, direction):
        k = len(attrs); dx = min(0.5, (w-0.7)/max(k-1, 1)); x0 = cx - w/2 + 0.35
        base = cy + h/2 if direction == 'up' else cy - h/2
        sgn = 1 if direction == 'up' else -1
        for i, (nm, ident) in enumerate(attrs):
            x = x0 + i*dx; L = 0.9 + (k-1-i)*0.62; yc = base + sgn*L
            line((x, base), (x, yc - sgn*0.17), z=1, lw=1.3)
            ax.add_patch(Circle((x, yc), 0.17, fc='black' if ident else 'white', ec='black', lw=1.3, zorder=3))
            ax.text(x+0.3, yc, nm, ha='left', va='center', fontsize=11, fontweight='bold', zorder=3)
    yA, yB = 14.0, 8.2
    cl = (3.6, yA, 3.6, 1.0); ve = (13.2, yA, 3.4, 1.0); ca = (23.9, yA, 5.4, 1.0)
    va = (3.6, yB, 2.8, 1.0); pa = (24.4, yB, 3.2, 1.0)
    PX, CX = 8.4, 18.0                      # centros dos losangos POSSUI e CLASSIFICA
    ER, ET, EB = 15.7, yB+1.2, yB-1.2       # retângulo da entidade associativa (direita, topo, base)
    # ligações
    line((cl[0]+cl[2]/2, yA), (PX-1.4, yA)); line((PX+1.4, yA), (ve[0]-ve[2]/2, yA))
    line((ve[0]+ve[2]/2, yA), (CX-1.8, yA)); line((CX+1.8, yA), (ca[0]-ca[2]/2, yA))
    line((13.2, yA-0.5), (13.2, yB+0.75))
    line((va[0]+va[2]/2, yB), (11.6, yB))
    line((14.8, yB), (18.4, yB)); line((20.8, yB), (pa[0]-pa[2]/2, yB))
    # entidades e relacionamentos
    entity(*cl, 'CLIENTE'); entity(*ve, 'VEÍCULO'); entity(*ca, 'CATEGORIA_VEÍCULO'); entity(*va, 'VAGA'); entity(*pa, 'PAGAMENTO')
    diamond(PX, yA, 2.8, 1.5, 'POSSUI'); diamond(CX, yA, 3.6, 1.5, 'CLASSIFICA'); diamond(19.6, yB, 2.4, 1.5, 'GERA')
    for inset in (0, 0.13):
        ax.add_patch(Rectangle((10.7+inset, EB+inset), 5.0-2*inset, 2.4-2*inset, fc=LBLUE if inset else 'white', ec=BLUE, lw=1.8, zorder=2))
    ax.text(10.98, ET-0.38, 'ESTADIA', ha='left', va='center', fontsize=11.5, fontweight='bold', zorder=4)
    diamond(13.2, yB, 3.2, 1.5, 'ESTACIONA')
    # atributos
    comb(*cl, [('id_cliente', True), ('nome', 0), ('cpf', 0), ('telefone (0,1)', 0), ('email (0,1)', 0), ('data_cadastro', 0)], 'up')
    comb(*ve, [('id_veiculo', True), ('placa', 0), ('modelo', 0), ('cor (0,1)', 0)], 'up')
    comb(*ca, [('id_categoria', True), ('nome', 0), ('valor_hora', 0), ('valor_maximo_diario', 0)], 'up')
    comb(*va, [('id_vaga', True), ('codigo', 0), ('setor', 0), ('tipo', 0), ('ativa', 0)], 'down')
    comb(13.2, yB, 5.0, 2.4, [('id_estadia', True), ('data_entrada', 0), ('data_saida (0,1)', 0), ('valor_total (0,1)', 0)], 'down')
    comb(*pa, [('id_pagamento', True), ('forma_pagamento', 0), ('valor_pago', 0), ('data_pagamento', 0)], 'down')
    # cardinalidades (mín,máx): linha de cima abaixo da linha (os atributos sobem), linha de baixo acima da linha
    d = 0.34
    card(5.5, yA-d, '(0,N)'); card(10.4, yA-d, '(1,1)'); card(15.0, yA-d, '(1,1)'); card(19.95, yA-d, '(0,N)')
    card(13.45, yA-1.25, '(0,N)'); card(5.65, yB+d, '(0,N)'); card(16.15, yB+d, '(0,1)'); card(21.4, yB+d, '(1,1)')
    # legenda
    ax.add_patch(Rectangle((0.5, 0.15), 26.9, 3.0, fc='#FAFAFA', ec='black', lw=1.0, zorder=1))
    L = ['Legenda',
         'Retângulo = entidade.   Losango = relacionamento.   Retângulo duplo com losango dentro = entidade associativa',
         '(ESTADIA resolve o N:N entre VEÍCULO e VAGA).   Círculo preto = atributo identificador.   Círculo branco = atributo comum.',
         '"(0,1)" após o nome do atributo = opcional (os demais são obrigatórios).   "(mín,máx)" junto à linha = cardinalidade da',
         'entidade naquele relacionamento (N = muitos).   Valores únicos além do identificador: CLIENTE.cpf, VEÍCULO.placa,',
         'VAGA.codigo e CATEGORIA_VEÍCULO.nome.']
    for i, t in enumerate(L):
        ax.text(0.8, 2.85-i*0.48, t, ha='left', va='center', fontsize=9.8, fontweight='bold' if i == 0 else 'normal', zorder=3)
    save(fig, 'DER_conceitual')

# =====================================================================  MODELO FÍSICO
TABLES = {
 'cliente': [(['PK'], 'id_cliente', 'integer', 1), ([], 'nome', 'varchar(100)', 1), (['UQ'], 'cpf', 'varchar(11)', 1),
             ([], 'telefone', 'varchar(15)', 0), ([], 'email', 'varchar(100)', 0), ([], 'data_cadastro', 'date', 1)],
 'categoria_veiculo': [(['PK'], 'id_categoria', 'integer', 1), (['UQ'], 'nome', 'varchar(30)', 1),
             ([], 'valor_hora', 'numeric(8,2)', 1), ([], 'valor_maximo_diario', 'numeric(8,2)', 1)],
 'veiculo': [(['PK'], 'id_veiculo', 'integer', 1), (['UQ'], 'placa', 'varchar(7)', 1), ([], 'modelo', 'varchar(60)', 1),
             ([], 'cor', 'varchar(20)', 0), (['FK'], 'id_cliente', 'integer', 1), (['FK'], 'id_categoria', 'integer', 1)],
 'vaga': [(['PK'], 'id_vaga', 'integer', 1), (['UQ'], 'codigo', 'varchar(5)', 1), ([], 'setor', 'char(1)', 1),
          ([], 'tipo', 'varchar(15)', 1), ([], 'ativa', 'boolean', 1)],
 'estadia': [(['PK'], 'id_estadia', 'integer', 1), (['FK'], 'id_veiculo', 'integer', 1), (['FK'], 'id_vaga', 'integer', 1),
             ([], 'data_entrada', 'timestamp', 1), ([], 'data_saida', 'timestamp', 0), ([], 'valor_total', 'numeric(8,2)', 0)],
 'pagamento': [(['PK'], 'id_pagamento', 'integer', 1), (['FK', 'UQ'], 'id_estadia', 'integer', 1),
               ([], 'forma_pagamento', 'varchar(15)', 1), ([], 'valor_pago', 'numeric(8,2)', 1), ([], 'data_pagamento', 'timestamp', 1)],
}
BADGE = {'PK': '#F4C542', 'FK': '#6DBE6D', 'UQ': '#5BA7E0'}
TW, HH, RH = 8.3, 0.8, 0.6

def fisico():
    XW, YH = 31.2, 17.6
    fig, ax = plt.subplots(figsize=(XW*U, YH*U)); ax.set_xlim(0, XW); ax.set_ylim(YH, 0); ax.axis('off'); ax.set_aspect('equal')
    pos = {'cliente': (0.6, 1.0), 'veiculo': (11.4, 1.0), 'categoria_veiculo': (22.2, 1.0),
           'pagamento': (0.6, 8.6), 'estadia': (11.4, 8.6), 'vaga': (22.2, 8.6)}
    def rowy(t, i): return pos[t][1] + HH + RH*i + RH/2
    def left(t): return pos[t][0]
    def right(t): return pos[t][0] + TW
    def draw_table(t):
        x, y = pos[t]; rows = TABLES[t]; h = HH + RH*len(rows)
        ax.add_patch(Rectangle((x, y), TW, h, fc='white', ec='#333333', lw=1.4, zorder=2))
        ax.add_patch(Rectangle((x, y), TW, HH, fc=BLUE, ec='#333333', lw=1.4, zorder=3))
        ax.text(x+TW/2, y+HH/2, t, ha='center', va='center', color='white', fontsize=11.5, fontweight='bold', zorder=4)
        for i, (bd, nm, tp, nn) in enumerate(rows):
            ry = y + HH + RH*i
            if i % 2 == 1: ax.add_patch(Rectangle((x+0.02, ry), TW-0.04, RH, fc='#F1F5FB', ec='none', zorder=2.5))
            for j, b in enumerate(bd):
                ax.add_patch(FancyBboxPatch((x+0.12+j*0.68, ry+0.1), 0.58, RH-0.2, boxstyle='round,pad=0,rounding_size=0.08', fc=BADGE[b], ec='#555555', lw=0.7, zorder=4))
                ax.text(x+0.12+j*0.68+0.29, ry+RH/2, b, ha='center', va='center', fontsize=7.6, fontweight='bold', zorder=5)
            ax.text(x+1.5, ry+RH/2, f'{nm}: {tp}', ha='left', va='center', fontsize=10.3, zorder=5,
                    fontweight='bold' if 'PK' in bd else 'normal', fontstyle='normal' if nn else 'italic', color='black' if nn else '#555555')
    def card(x, y, t, ha='left'):
        ax.text(x, y, t, ha=ha, va='center', fontsize=10.3, fontweight='bold', zorder=6, bbox=dict(fc='white', ec='none', pad=0.5))
    def conn(pts, arrow=True):
        xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
        ax.plot(xs, ys, color='black', lw=1.4, zorder=1, solid_joinstyle='miter')
        if arrow:   # seta no lado da chave estrangeira (filha)
            (x1, y1), (x2, y2) = pts[-2], pts[-1]; d = 1 if x2 > x1 else -1
            if abs(x2-x1) > 1e-9:
                ax.add_patch(Polygon([(x2, y2), (x2-d*0.35, y2-0.17), (x2-d*0.35, y2+0.17)], fc='black', ec='black', zorder=6))
            else:
                d = 1 if y2 > y1 else -1
                ax.add_patch(Polygon([(x2, y2), (x2-0.17, y2-d*0.35), (x2+0.17, y2-d*0.35)], fc='black', ec='black', zorder=6))
    # ---------- relacionamentos (pai -> filha)
    gx1, gx2 = (right('cliente')+left('veiculo'))/2, (right('veiculo')+left('categoria_veiculo'))/2
    conn([(right('cliente'), rowy('cliente', 0)), (gx1, rowy('cliente', 0)), (gx1, rowy('veiculo', 4)), (left('veiculo'), rowy('veiculo', 4))])
    card(right('cliente')+0.12, rowy('cliente', 0)-0.3, '(0,N)'); card(left('veiculo')-0.12, rowy('veiculo', 4)-0.3, '(1,1)', 'right')
    conn([(left('categoria_veiculo'), rowy('categoria_veiculo', 0)), (gx2, rowy('categoria_veiculo', 0)), (gx2, rowy('veiculo', 5)), (right('veiculo'), rowy('veiculo', 5))])
    card(left('categoria_veiculo')-0.12, rowy('categoria_veiculo', 0)-0.3, '(0,N)', 'right'); card(right('veiculo')+0.12, rowy('veiculo', 5)-0.3, '(1,1)')
    vx = pos['veiculo'][0] + TW/2; vb = pos['veiculo'][1] + HH + RH*6; et = pos['estadia'][1]
    conn([(vx, vb), (vx, et)])
    card(vx+0.2, vb+0.4, '(0,N)'); card(vx+0.2, et-0.4, '(1,1)')
    conn([(left('vaga'), rowy('vaga', 0)), (gx2, rowy('vaga', 0)), (gx2, rowy('estadia', 2)), (right('estadia'), rowy('estadia', 2))])
    card(left('vaga')-0.12, rowy('vaga', 0)-0.3, '(0,N)', 'right'); card(right('estadia')+0.12, rowy('estadia', 2)-0.3, '(1,1)')
    conn([(left('estadia'), rowy('estadia', 0)), (gx1, rowy('estadia', 0)), (gx1, rowy('pagamento', 1)), (right('pagamento'), rowy('pagamento', 1))])
    card(left('estadia')-0.12, rowy('estadia', 0)-0.3, '(0,1)', 'right'); card(right('pagamento')+0.12, rowy('pagamento', 1)-0.3, '(1,1)')
    for t in TABLES: draw_table(t)
    # ---------- legenda
    ax.add_patch(Rectangle((0.6, 14.1), 29.9, 3.2, fc='#FAFAFA', ec='black', lw=1.0, zorder=1))
    ax.text(0.9, 14.55, 'Legenda', ha='left', va='center', fontsize=10, fontweight='bold')
    for j, (b, d) in enumerate([('PK', 'chave primária'), ('FK', 'chave estrangeira'), ('UQ', 'valor único (UNIQUE)')]):
        x = 0.9 + j*6.4
        ax.add_patch(FancyBboxPatch((x, 14.9), 0.58, 0.4, boxstyle='round,pad=0,rounding_size=0.08', fc=BADGE[b], ec='#555555', lw=0.7))
        ax.text(x+0.29, 15.1, b, ha='center', va='center', fontsize=7.6, fontweight='bold'); ax.text(x+0.8, 15.1, d, ha='left', va='center', fontsize=9.6)
    ax.text(20.4, 15.1, 'Itálico cinza = coluna opcional (aceita NULL).', ha='left', va='center', fontsize=9.6)
    LG = ['"(mín,máx)" junto à linha = cardinalidade da tabela no relacionamento. A seta aponta para a tabela que contém a chave estrangeira.',
          'Colunas de id: integer GENERATED BY DEFAULT AS IDENTITY.   Todas as FKs: ON DELETE RESTRICT, ON UPDATE CASCADE.',
          'Índices únicos parciais em estadia(id_vaga) e estadia(id_veiculo) onde data_saida IS NULL.   Versão final (após 02_alteracoes.sql).']
    for i, t in enumerate(LG):
        ax.text(0.9, 15.7+i*0.5, t, ha='left', va='center', fontsize=9.4)
    save(fig, 'Modelo_fisico')

if __name__ == '__main__':
    der(); fisico(); print('ok')
