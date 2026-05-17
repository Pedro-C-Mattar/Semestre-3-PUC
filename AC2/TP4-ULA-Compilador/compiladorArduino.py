#-------------------------------------------------
# Tabela de Instruções | Codigo Hexadecimal da ULA
#-------------------------------------------------

# Tabela que associa cada mnemônico ao seu código hexadecimal da ULA
# Padronizado em Maiusculo
tabela_instrucao = {
    "COPIAA": "0",
    "COPIAB": "1",
    "AXB": "2",
    "NAXNB": "3",
    "AEBN": "4",
    "NB": "5",
    "NAONB": "6",
    "NA": "7",
    "AONB": "8",
    "UML": "9",
    "ZEROL": "A",
    "AEB": "B",
    "NAEB": "C",
    "AENB": "D",
    "AOB": "E",
    "NAENB": "F"
}

#-------------------------------
# Função de Conversão de Arquivo
#-------------------------------

# Função que lê um arquivo .ula e gera um arquivo .hex
def processar_arquivo(entrada, saida):

    # Guardam os valores atuais de X e Y
    X = None
    Y = None

    # Indica se estamos dentro do bloco "inicio: ... fim."
    dentro = False

    # Abre o arquivo de entrada para leitura e o de saída para escrita
    with open(entrada, "r") as f_in, open(saida, "w") as f_out:

        # Percorre o arquivo linha por linha
        for linha in f_in:

            # Remove espaços no início e fim
            linha = linha.strip()

            # Remove TODOS os espaços internos
            linha = linha.replace(" ", "")

            # Ignora linhas vazias
            if not linha:
                continue
            
            #----------------------------
            # Nomalização de inicio e fim
            #----------------------------

            # Normaliza a linha para facilitar detecção de "inicio" e "fim"
            linha_normalizada = linha.lower().replace(":", "").replace(".", "")
            
            # Detecta início do programa (inicio ou inicio:)
            if linha_normalizada == "inicio":
                dentro = True
                continue

            # Detecta fim do programa (fim ou fim.)
            if linha_normalizada == "fim":
                break

            # Ignora tudo fora do bloco "inicio...fim"
            if not dentro:
                continue

            # Remove o ";" das instruções
            linha = linha.replace(";", "")

            #-------------------
            # Processamento de X
            #-------------------

            # Verifica se é um valor de X (Padronizado)
            if linha.upper().startswith("X="):

                # Extrai o valor de X
                valor = linha.split("=")[1].upper()
                try:
                    # Se for número - trata como decimal
                    if valor.isdigit():
                        X = int(valor)
                    else:
                        # Se tiver letra - trata como hexadecimal
                        X = int(valor, 16)
                except:
                    raise ValueError(f"Valor inválido para X: {linha}")

                # Verifica se X está no intervalo válido hexadecimal
                if not (0 <= X <= 15):
                    raise ValueError("X deve estar entre 0 e 15")

            #-------------------
            # Processamento de Y
            #-------------------

            # Verifica se é um valor de Y (Padronizado)
            elif linha.upper().startswith("Y="):

                # Extrai o valor de Y
                valor = linha.split("=")[1].upper()
                try:
                    # Se for número - trata como decimal
                    if valor.isdigit():
                        Y = int(valor)
                    else:
                        # Se tiver letra - trata como hexadecimal
                        Y = int(valor, 16)
                except:
                    raise ValueError(f"Valor inválido para Y: {linha}")

                # Verifica intervalo válido hexadecimal
                if not (0 <= Y <= 15):
                    raise ValueError("Y deve estar entre 0 e 15")

            #-------------------
            # Processamento de W
            #-------------------

            # Verifica se é um valor de W (instrução) (Padronizado)
            elif linha.upper().startswith("W="):

                # Extrai a instrução depois do "=" para instrucao (Padronizado)
                instrucao = linha.split("=")[1].strip().upper()

                # Verifica se a instrução existe na tabela da ULA
                if instrucao not in tabela_instrucao:
                    raise ValueError(f"Instrução inválida: {instrucao}")

                # Verifica se X e Y já foram definidos antes da operação
                if X is None or Y is None:
                    raise ValueError("X ou Y não definidos antes da operação")

                #-----------------------------------
                # Geração dos códigos em hexadecimal
                #-----------------------------------

                # Converte X e Y para hexadecimal
                hx = format(X, 'X')
                hy = format(Y, 'X')

                # Obtém o código hexadecimal da instrução
                codigo = tabela_instrucao[instrucao]

                # Escreve no arquivo de saída no formato: XYW
                f_out.write(f"{hx}{hy}{codigo}\n")

        # Fim da função de conversão de arquivos ULA

#---------------------
# Execução do programa
#---------------------

# Arquivo de entrada (.ula)
arquivo_entrada = "testeula.ula"

# Arquivo de saída (.hex)
arquivo_saida = "testeula.hex"

# Chamada da função dos arquivos
processar_arquivo(arquivo_entrada, arquivo_saida)