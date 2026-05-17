// PROJETO ULA 4 BITS - Arquiteura de Computadores 2 Romanelli ARDUINO
// VARIÁVEIS GLOBAIS

String memoria[100]; // Vetor memória que suporta 100 instruções
int PC = 0;          // Program Counter - Índice da instrução atual
int W = 0;           // Acumulador/Resultado da ULA
int X = 0;           // Primeiro Argumento
int Y = 0;           // Segundo Argumento

int totalInstrucoes = 0;  // Contador de instruções carregadas
bool executando = false;  // Controla se estamos na fase de Carga ou Execução

//Banco de Registradores 
int registradores[4]; // [PC, W, X, Y]

// Configurações LEDs

void setup() {
  Serial.begin(9600); // Inicializa a comunicação serial
  
  pinMode(13, OUTPUT); // F3 pino verde    (2^3) - Bit mais significativo
  pinMode(12, OUTPUT); // F2 pino azul     (2^2)
  pinMode(11, OUTPUT); // F1 pino amarelo  (2^1)
  pinMode(10, OUTPUT); // F0 pino vermelho (2^0) - Bit menos significativo
  
  Serial.println("Cole as instrucoes .hex e digite 'S' para executar:");
}

// FUNÇÕES 

// Converte um caractere hexadecimal (0-9, A-F) para inteiro (0-15)
int hexToInt(char hexChar) {
  if (hexChar >= '0' && hexChar <= '9') return hexChar - '0';
  if (hexChar >= 'A' && hexChar <= 'F') return hexChar - 'A' + 10;
  if (hexChar >= 'a' && hexChar <= 'f') return hexChar - 'a' + 10;
  return 0;
}

// Atualiza os LEDs com base nos 4 bits do resultado da ULA (Registrador W)
void atualizaLEDs(int resultado) {
  digitalWrite(10, bitRead(resultado, 0)); // Atualiza F0
  digitalWrite(11, bitRead(resultado, 1)); // Atualiza F1
  digitalWrite(12, bitRead(resultado, 2)); // Atualiza F2
  digitalWrite(13, bitRead(resultado, 3)); // Atualiza F3
}

// Imprime o DUMP de Memória e Registradores
void dumpEstado() {
  Serial.print("Memoria: | ");
  for (int i = 0; i < totalInstrucoes; i++) {
    if (i == PC) {
      Serial.print("->"); // Marca a próxima instrução a ser executada
    }
    Serial.print(memoria[i]);
    Serial.print(" | ");
  }
  Serial.println();
  
  // Imprime Banco de registradores: PC, W, X, Y
  Serial.print("Registradores: | ");
  Serial.print(PC); Serial.print(" | ");
  Serial.print(W, HEX); Serial.print(" | "); 
  Serial.print(X, HEX); Serial.print(" | ");
  Serial.print(Y, HEX); Serial.println(" |");
  Serial.println();
}


// LOOP PRINCIPAL (Ciclo de Máquina)

void loop() {
  
 
  // FASE 1: CARGA NA MEMÓRIA (Apenas salva, não executa a ULA)
  
  if (!executando && Serial.available() > 0) {
    String entrada = Serial.readStringUntil(' ');
    //entrada.trim(); // Limpa a string recebida
    
    // Condição de início da execução
    if (entrada == "S" || entrada == "s") {
      executando = true;
      dumpEstado(); // Mostra o Dump inicial com PC e registradores zerados
      delay(4000);  // Pausa de 4 segundos
    } 
    // Armazena instrução válida (Ex: "C6B")
    else if (entrada.length() == 3) {
      memoria[totalInstrucoes] = entrada;
      totalInstrucoes++;
    }
  }

  
  // FASE 2: EXECUÇÃO DO PROGRAMA (O Ciclo da ULA)
  
  if (executando && PC < totalInstrucoes) {
    
    // 1. BUSCA (Fetch): Lê a instrução atual baseada no PC
    String instAtual = memoria[PC];
    
    // 2. DECODIFICAÇÃO (Decode): Separa os valores de X, Y e S
    X = hexToInt(instAtual.charAt(0)); 
    Y = hexToInt(instAtual.charAt(1)); 
    int S = hexToInt(instAtual.charAt(2)); 
    
    // 3. EXECUÇÃO (Execute - Tabela 2 do roteiro)
    switch (S) {
      case 0:  W = X; break;                  // CopiaA: W = X
      case 1:  W = Y; break;                  // CopiaB: W = Y
      case 2:  W = X ^ Y; break;              // AxB: W = X XOR Y
      case 3:  W = (~X) ^ (~Y); break;        // nAxnB: W = (NOT X) XOR (NOT Y)
      case 4:  W = ~(X & Y); break;           // AeBn: W = NOT (X AND Y)
      case 5:  W = ~Y; break;                 // nB: W = NOT Y
      case 6:  W = (~X) | (~Y); break;        // nAonB: W = (NOT X) OR (NOT Y)
      case 7:  W = ~X; break;                 // nA: W = NOT X
      case 8:  W = X | (~Y); break;           // AonB: W = X OR (NOT Y)
      case 9:  W = 15; break;                 // UmL: W = 1111 (15 em decimal)
      case 10: W = 0; break;                  // ZeroL: W = 0000
      case 11: W = X & Y; break;              // AeB: W = X AND Y
      case 12: W = (~X) & Y; break;           // nAeB: W = (NOT X) AND Y
      case 13: W = X & (~Y); break;           // AenB: W = X AND (NOT Y)
      case 14: W = X | Y; break;              // AoB: W = X OR Y
      case 15: W = (~X) & (~Y); break;        // nAenB: W = (NOT X) AND (NOT Y)
      
      default: break;
    }
    
  
    W = W & 0x0F; 
    
    // 4. ATUALIZAÇÃO DO HARDWARE: Acende os LEDs correspondentes
    atualizaLEDs(W);
    
    // 5. ATUALIZAÇÃO DO PC: Pula para a próxima instrução
    PC++; 
    
    // 6. DUMP E DELAY
    dumpEstado(); // Imprime o estado da máquina na tela
    delay(4000);  // Pausa de 4 segundos
    
    if (PC == totalInstrucoes) {
      Serial.println("Programa concluido !");
    }
  }
}
