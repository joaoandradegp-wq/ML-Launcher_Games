#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
criar_zips.py - monta os ZIPs de instalação do ML Launcher (um por pacote do instalar.json).

Uso (abra o terminal na pasta raiz dos jogos, a que tem BIN, DOS, INSTALL, ISO e POINT):

    cd /home/phobos/Deimos/DOS/
    python3 /caminho/do/criar_zips.py                 # cria todos os ZIPs
    python3 /caminho/do/criar_zips.py --so aitd3,pan  # cria só esses
    python3 /caminho/do/criar_zips.py --simular       # só mostra o que faria (não grava nada)
    python3 /caminho/do/criar_zips.py --listar        # lista os pacotes

Os ZIPs vão para a pasta de saída (padrão abaixo) com o nome <id>.zip, no layout que o instalador
do ML Launcher espera. Saves de jogos ficam de fora (as pastas SAVE* entram vazias).
Não precisa instalar nada: usa só o Python 3 que já vem no Linux Mint.

Para incluir um jogo novo, veja o bloco "COMO ACRESCENTAR UM JOGO NOVO" logo acima do dicionário PACOTES.
"""
import argparse
import os
import re
import sys
import time
import zipfile

SAIDA_PADRAO = '/home/phobos/Server/Phobos/Setup/ML Launcher'

# =============================================================================================
# COMO ACRESCENTAR UM JOGO NOVO
# =============================================================================================
# Cada linha do dicionário PACOTES é um ZIP:
#
#     'id': [(pasta_de_origem, destino_no_zip), (pasta_de_origem, destino_no_zip), ...],
#
#   id              nome do pacote: o MESMO id do pacote no instalar.json. O ZIP sai como <id>.zip.
#   pasta_de_origem caminho a partir da raiz dos jogos (a pasta que tem BIN, DOS, INSTALL, ISO,
#                   POINT), com barras normais "/". Maiúsculas/minúsculas não importam.
#   destino_no_zip  '' (vazio) = o CONTEÚDO da pasta vai solto na raiz do ZIP.
#                   'X'        = vai para dentro da pasta X do ZIP (pode ter subpastas: 'WIN/HH').
#
# Passo a passo:
#   1. Descubra de onde o jogo é lido no Catalogo.pas. Cada "mount"/"imgmount" do autoexec aponta
#      para uma pasta ou imagem (ex.: {APP}INSTALL\WORMS e {APP}ISO\WORMS\CDWORMS.cue).
#      Cada pasta usada vira uma tupla (pasta_de_origem, destino_no_zip).
#   2. Copie o destino de um jogo PARECIDO que já funciona e que já está na lista abaixo:
#        - DOSBox com "mount c" + ISO (Timegate, Twinsen, Ace Ventura): a pasta do "mount c" com
#          destino '' e a pasta da ISO com destino = nome do jogo.
#        - Windows 3.11 (Atmosfear, Hell Cab): INSTALL/WIN/<jogo> com destino 'WIN/<jogo>'.
#        - Windows 95 por imagem de disco (Hunter Hunted): igual ao anterior, mas a pasta
#          INSTALL/WIN/<jogo> guarda a imagem do Windows (SO.IMG).
#        - ScummVM / EXE (POINT): a pasta POINT/<jogo> com destino ''.
#      O script só empacota: o layout certo depende do instalar.json e do instalador. Se o jogo
#      novo for diferente de todos, o ZIP sai, mas pode não instalar direito.
#   3. Acrescente a linha no FIM do dicionário (no ponto marcado "JOGOS NOVOS").
#   4. Confira antes de gravar (não escreve nada):
#          python3 criar_zips.py --listar                  # o id novo aparece na lista?
#          python3 criar_zips.py --simular --so <id>       # pastas, arquivos, tamanho, saves
#   5. Crie só o ZIP novo:
#          python3 criar_zips.py --so <id>
#      Relatório com tudo que foi feito: zips_relatorio.txt, na pasta de saída.
#   6. Crie a entrada do mesmo id no instalar.json. Este script só faz o ZIP.
#
# Cuidados:
#   - Pasta não encontrada: o script mostra ERRO e não cria o ZIP. Confira o caminho da origem.
#   - CONFLITO: uma pasta solta dentro do ZIP com o mesmo nome de uma pasta de destino. Mude o
#     destino ou a organização das pastas.
#   - Saves ficam de fora: pastas SAVE00, SAVEGAME, SAVES... entram vazias e arquivos *.sav são
#     ignorados. Para outro nome de save, ajuste PASTAS_SAVE / ARQUIVOS_SAVE mais abaixo.
#     Arquivos que PODEM ser save (como TSAV) entram no ZIP e aparecem como CONFIRA.
#   - Mais de 2 GiB: o script avisa que não cabe em release do GitHub.
#   - Imagens de disco (.img do Windows 95): o script não olha dentro delas. Use uma cópia limpa
#     (sem jogo salvo nem arquivos de teste), com o DOSBox-X fechado.
# =============================================================================================

# ---------------------------------------------------------------------------------------------
# PACOTES: id do JSON -> lista de (pasta de origem a partir da raiz, destino dentro do ZIP)
#   destino ''   = o conteúdo da pasta vai SOLTO na raiz do ZIP
#   destino 'X'  = vai para a pasta X do ZIP (X pode ter subpastas: 'WIN/FEAR')
# ---------------------------------------------------------------------------------------------
PACOTES = {
    # Alone in the Dark (1 ZIP por jogo; o Jack in the Dark vai junto com o Alone 2)
    'aitd1': [('INSTALL/INFOGRAM/INDARK', ''), ('ISO/ALONE1', 'ALONE1')],
    'aitd2': [('INSTALL/INFOGRAM/INDARK2', 'INDARK2'), ('ISO/ALONE2', 'ALONE2')],
    'aitd3': [('INSTALL/INFOGRAM/INDARK3', 'INFOGRAM/INDARK3'),
              ('INSTALL/I-MOTION/INDARK3', 'I-MOTION/INDARK3'),
              ('ISO/ALONE3', 'ALONE3'), ('ISO/ALONE3_ENG', 'ALONE3_ENG')],
    # jogos com pasta interna de mesmo nome do jogo: os arquivos vão dentro de WIN/<jogo>/
    'atmos': [('INSTALL/WIN/FEAR', 'WIN/FEAR'), ('ISO/ATMOSFEAR', 'ATMOSFEAR')],
    'hell': [('INSTALL/WIN/HELLCAB', 'WIN/HELLCAB'), ('ISO/HELLCAB', 'HELLCAB')],
    'blood': [('INSTALL/BLOOD', '')],
    'crunch': [('ISO/ISO', '')],
    # ScummVM / EXE (POINT)
    'dig': [('POINT/DIG', '')],
    'ft': [('POINT/FT', '')],
    'knight': [('POINT/GK', '')],
    'loom': [('POINT/LOOM', '')],
    'samnmax': [('POINT/SAMNMAX', '')],
    'dott': [('POINT/MMD', 'MMD'), ('POINT/DOTT/tentacle', 'tentacle')],
    'indy': [('POINT/CRUSADE', 'CRUSADE'), ('POINT/ATLANTIS', 'ATLANTIS')],
    'monkey': [('POINT/MONKEY', 'MONKEY'), ('POINT/MONKEY2', 'MONKEY2')],
    # DOSBox com ISO/CUE
    'gate': [('INSTALL/INFOGRAM/TIMEGATE', ''), ('ISO/TIMEGATE', 'TIMEGATE')],
    'ody': [('INSTALL/TWINSEN', ''), ('ISO/TWINSEN', 'TWINSEN')],
    'time': [('INSTALL/TIME', ''), ('ISO/COMMANDO', 'COMMANDO')],
    'constructor': [('INSTALL/ACCLAIM/CN', 'ACCLAIM/CN'), ('ISO/CONSTRUCTOR', 'CONSTRUCTOR')],
    'ace': [('INSTALL/WIN/ACE', ''), ('ISO/ACE', 'ACE')],
    'arcade': [('INSTALL/WIN/ARCADE', ''), ('ISO/ARCADE', 'ARCADE')],
    # só uma pasta
    'sierra': [('INSTALL/SIERRA/Phantasmagoria', '')],   # ~2,13 GB: passa do limite do GitHub
    'necro': [('INSTALL/NECRO', '')],
    'war2': [('INSTALL/WAR2', '')],
    'sban': [('DOS/SBAN', '')],
    'carmen': [('DOS/CARMEN', '')],
    'elifoot': [('DOS/ELIFOOT', '')],
    'home': [('DOS/HOME', '')],
    'srod': [('DOS/SROD', '')],
    'prince': [('DOS/PRINCE', '')],
    'prince2': [('DOS/PRINCE2', '')],
    'california': [('DOS/CG2', '')],
    'indy500': [('DOS/INDY', '')],
    'tunnels': [('DOS/TUNNELS', '')],
    'bball': [('DOS/BBALL', '')],
    'pan': [('DOS/PAN', '')],
    # ---- JOGOS NOVOS: acrescente as linhas abaixo (veja "COMO ACRESCENTAR UM JOGO NOVO") ----
    # DOSBox com ISO/CUE, mesmo modelo do Timegate
    'worms': [('INSTALL/WORMS', ''), ('ISO/WORMS', 'WORMS')],
    'mdk': [('INSTALL/SHINY/MDK', ''), ('ISO/MDK', 'MDK')],
    'lenny': [('INSTALL/WIN/LENNY', 'WIN/LENNY'), ('ISO/LENNY', 'LENNY')],
    # Windows 95 por imagem de disco (SO.IMG em INSTALL/WIN/HH), mesmo modelo do Atmosfear
    'hunter': [('INSTALL/WIN/HH', 'WIN/HH'), ('ISO/HH', 'HH')],
    'sanit': [('INSTALL/WIN/SANITARIUM', 'WIN/SANITARIUM'), ('ISO/SANITARIUM', 'SANITARIUM')],
}

# ---- o que NÃO entra nos ZIPs -----------------------------------------------------------------
# conteúdo de pastas de save (a pasta em si entra vazia): SAVE00, SAVE02, SAVEGAME...
PASTAS_SAVE = re.compile(r'^(save\d*|savegame|saves)$', re.IGNORECASE)
# arquivos de save soltos: PRINCE.SAV, HOTROD1.SAV...
ARQUIVOS_SAVE = re.compile(r'\.sav$', re.IGNORECASE)
# lixo de sistema
LIXO = re.compile(r'^(thumbs\.db|desktop\.ini|\.ds_store|\.directory|\.trash.*)$|~$', re.IGNORECASE)
# arquivos que podem ser save mas NÃO são excluídos: só aparecem no relatório para você conferir
TALVEZ_SAVE = re.compile(r'^tsav$', re.IGNORECASE)

# já comprimidos: vão só armazenados (mais rápido, mesmo tamanho)
SEM_COMPRESSAO = re.compile(r'\.(rbt|vmd|avi|mp3|ogg|zip|rar|7z|jpg|png|flac)$', re.IGNORECASE)

LIMITE_GITHUB = 2 * 1024 ** 3


def tamanho(n):
    if n >= 1024 ** 3:
        return '%.2f GB' % (n / 1024 ** 3)
    if n >= 1024 ** 2:
        return '%.1f MB' % (n / 1024 ** 2)
    return '%.0f KB' % (n / 1024)


def resolver(raiz, rel):
    """Acha a pasta ignorando maiúsculas/minúsculas (o catálogo e o Linux nem sempre combinam)."""
    atual = raiz
    for parte in rel.split('/'):
        if not parte:
            continue
        try:
            nomes = os.listdir(atual)
        except OSError:
            return None
        achado = parte if parte in nomes else next((n for n in nomes if n.lower() == parte.lower()), None)
        if achado is None:
            return None
        atual = os.path.join(atual, achado)
    return atual if os.path.isdir(atual) else None


def varrer(origem, destino):
    """Devolve (entradas, excluidos, suspeitos).
    entradas: lista de (caminho_abs, arcname, eh_pasta, tamanho, compress_type)."""
    entradas, excluidos, suspeitos = [], [], []
    prefixo = destino.strip('/')
    for dirpath, dirnames, filenames in os.walk(origem):
        dirnames.sort()
        filenames.sort()
        rel = os.path.relpath(dirpath, origem)
        partes = [] if rel == '.' else rel.split(os.sep)
        dentro_save = any(PASTAS_SAVE.match(p) for p in partes)

        if partes:  # entrada de pasta (mantém pastas vazias, ex.: SAVE00)
            arc = '/'.join(([prefixo] if prefixo else []) + partes) + '/'
            entradas.append((dirpath, arc, True, 0, zipfile.ZIP_STORED))

        for nome in filenames:
            caminho = os.path.join(dirpath, nome)
            arc = '/'.join(([prefixo] if prefixo else []) + partes + [nome])
            if LIXO.search(nome):
                continue
            if dentro_save or ARQUIVOS_SAVE.search(nome):
                excluidos.append(arc)
                continue
            if TALVEZ_SAVE.match(nome):
                suspeitos.append(arc)
            try:
                tam = os.path.getsize(caminho)
            except OSError:
                tam = 0
            ct = zipfile.ZIP_STORED if SEM_COMPRESSAO.search(nome) else zipfile.ZIP_DEFLATED
            entradas.append((caminho, arc, False, tam, ct))
    return entradas, excluidos, suspeitos


def montar(pid, partes, raiz, saida, simular, log):
    linhas = ['== %s' % pid]
    todas, excl, susp = [], [], []
    for origem_rel, destino in partes:
        origem = resolver(raiz, origem_rel)
        if origem is None:
            linhas.append('   ERRO: pasta não encontrada: %s' % origem_rel)
            log.extend(linhas)
            print('  ERRO: pasta não encontrada: %s' % origem_rel)
            return False
        e, x, s = varrer(origem, destino)
        todas.extend(e)
        excl.extend(x)
        susp.extend(s)
        linhas.append('   %s  ->  %s' % (origem_rel, ('/' + destino + '/') if destino else '(raiz do ZIP)'))

    # segurança: pasta solta com o mesmo nome de uma pasta de destino do ZIP = conflito
    tops_destino = {d.split('/')[0].lower() for _, d in partes if d}
    soltas = {a.split('/')[0].lower() for _, a, _, _, _ in todas
              if '/' in a.rstrip('/') and not any(a.lower().startswith(d.lower() + '/') for _, d in partes if d)}
    conflito = tops_destino & soltas
    if conflito:
        msg = 'CONFLITO: pasta(s) solta(s) com nome igual a uma pasta de destino: %s' % ', '.join(sorted(conflito))
        linhas.append('   ' + msg)
        print('  ' + msg)
        log.extend(linhas)
        return False

    arquivos = [t for t in todas if not t[2]]
    total = sum(t[3] for t in arquivos)
    print('  %d arquivos, %s (sem compressão)%s' % (len(arquivos), tamanho(total),
          ', %d de save ignorados' % len(excl) if excl else ''))
    linhas.append('   %d arquivos, %s' % (len(arquivos), tamanho(total)))
    for a in excl:
        linhas.append('   [save ignorado] %s' % a)
    for a in susp:
        linhas.append('   [CONFIRA: pode ser save, foi incluído] %s' % a)
        print('  CONFIRA: %s pode ser save (foi incluído)' % a)

    if simular:
        log.extend(linhas)
        return True

    destino_zip = os.path.join(saida, pid + '.zip')
    tmp = destino_zip + '.tmp'
    inicio = time.time()
    feito = 0
    ultimo = -1
    try:
        with zipfile.ZipFile(tmp, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6,
                             allowZip64=True, strict_timestamps=False) as zf:
            for caminho, arc, eh_pasta, tam, ct in todas:
                if eh_pasta:
                    zf.write(caminho, arc)
                    continue
                zf.write(caminho, arc, compress_type=ct)
                feito += tam
                if total and feito * 100 // total != ultimo:
                    ultimo = feito * 100 // total
                    sys.stdout.write('\r  gravando... %3d%%  (%s / %s)   ' %
                                     (ultimo, tamanho(feito), tamanho(total)))
                    sys.stdout.flush()
        os.replace(tmp, destino_zip)
    except Exception as e:   # noqa
        if os.path.exists(tmp):
            os.remove(tmp)
        print('\n  ERRO ao gravar: %s' % e)
        linhas.append('   ERRO ao gravar: %s' % e)
        log.extend(linhas)
        return False

    final = os.path.getsize(destino_zip)
    print('\r  OK  %s  (%s, %.0fs)                    ' % (pid + '.zip', tamanho(final), time.time() - inicio))
    linhas.append('   ZIP: %s  (%s)' % (pid + '.zip', tamanho(final)))
    if final >= LIMITE_GITHUB:
        aviso = 'ATENÇÃO: passa de 2 GiB, não cabe em release do GitHub; hospede em outro lugar.'
        print('  ' + aviso)
        linhas.append('   ' + aviso)
    log.extend(linhas)
    return True


def main():
    ap = argparse.ArgumentParser(description='Cria os ZIPs de instalação do ML Launcher.')
    ap.add_argument('--raiz', default=os.getcwd(), help='pasta raiz dos jogos (padrão: pasta atual)')
    ap.add_argument('--saida', default=SAIDA_PADRAO, help='pasta onde os ZIPs serão gravados')
    ap.add_argument('--so', default='', help='ids separados por vírgula (ex.: aitd3,pan)')
    ap.add_argument('--simular', action='store_true', help='só mostra o que seria feito')
    ap.add_argument('--listar', action='store_true', help='lista os pacotes e sai')
    a = ap.parse_args()

    if a.listar:
        for pid, partes in PACOTES.items():
            print('%-12s %s' % (pid, ' + '.join(o for o, _ in partes)))
        return 0

    raiz = os.path.abspath(a.raiz)
    if not (resolver(raiz, 'INSTALL') and resolver(raiz, 'ISO')):
        print('A pasta "%s" não parece ser a raiz dos jogos (faltam INSTALL e ISO).' % raiz)
        print('Abra o terminal na pasta certa ou use --raiz /caminho/da/pasta')
        return 2

    ids = list(PACOTES)
    if a.so:
        pedidos = [p.strip().lower() for p in a.so.split(',') if p.strip()]
        desconhecidos = [p for p in pedidos if p not in PACOTES]
        if desconhecidos:
            print('Pacote(s) desconhecido(s): %s' % ', '.join(desconhecidos))
            return 2
        ids = pedidos

    saida = os.path.abspath(a.saida)
    if not a.simular:
        os.makedirs(saida, exist_ok=True)

    print('Raiz : %s' % raiz)
    print('Saída: %s%s' % (saida, '   (SIMULAÇÃO)' if a.simular else ''))
    log = ['Relatório de criação dos ZIPs - %s' % time.strftime('%d/%m/%Y %H:%M'),
           'Raiz: %s' % raiz, '']
    falhas = []
    for pid in ids:
        print('\n[%s]' % pid)
        if not montar(pid, PACOTES[pid], raiz, saida, a.simular, log):
            falhas.append(pid)
        log.append('')

    if not a.simular:
        with open(os.path.join(saida, 'zips_relatorio.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(log) + '\n')

    print('\n%d pacote(s) processado(s), %d com erro%s' %
          (len(ids), len(falhas), (': ' + ', '.join(falhas)) if falhas else ''))
    return 1 if falhas else 0


if __name__ == '__main__':
    sys.exit(main())
