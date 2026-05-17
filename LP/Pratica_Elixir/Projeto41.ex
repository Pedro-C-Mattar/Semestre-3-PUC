# Módulo que implementa um chat simples entre dois processos.
defmodule Chat do
  # Usa `spawn` para criar processos-usuário e troca de mensagens entre eles.
  def start do
    # Processo principal que gerencia os usuários e o loop de entrada
    main = self()

    # Cria dois processos "usuário" com nomes fixos
    pid1 = spawn(fn -> user("Pedro", main) end)
    pid2 = spawn(fn -> user("Maria", main) end)

    # Aguarda as mensagens de entrada dos dois usuários
    Chat.waitEntrada(2)

    # Inicia o loop principal que lê comandos do console
    Chat.loop(pid1, pid2)
  end

  # Aguarda `n` mensagens {:joined, name} e imprime confirmação de entrada.
  def waitEntrada(n) do
    if n > 0 do
      receive do
        {:joined, name} ->
          IO.puts("\n#{name} entrou no chat.")
          Chat.waitEntrada(n - 1)
      end
    end
  end

  # Loop principal: lê entrada do console e encaminha mensagens.
  def loop(pid1, pid2) do
    input =
      IO.gets("\nDigite (Usuario msg / sair): ")
      |> String.trim()

    case input do
      "sair" ->
        # Envia sinal de parada para ambos os usuários
        send(pid1, :stop)
        send(pid2, :stop)
        IO.puts("\nEncerrando chat...")

      _ ->
        case String.split(input, " ", parts: 2) do
          ["Pedro", msg] ->
            # Encaminha mensagem do Pedro para Maria
            send(pid2, {:msg, "Pedro", msg})

            Chat.wait()
            Chat.loop(pid1, pid2)

          ["Maria", msg] ->
            # Encaminha mensagem da Maria para Pedro
            send(pid1, {:msg, "Maria", msg})

            Chat.wait()
            Chat.loop(pid1, pid2)

          _ ->
            IO.puts("Formato inválido! Use: Nome mensagem")
            Chat.loop(pid1, pid2)
        end
    end
  end

  # Espera por um sinal `:printed` indicando que a confirmação de mensagem terminou.
  def wait do
    receive do
      :printed -> :ok
    end
  end

  # Comportamento de um usuário (processo)
  def user(name, main) do
    # Notifica o processo principal que este usuário entrou
    send(main, {:joined, name})

    receive do
      {:msg, from, text} ->
        IO.puts("\n#{name} recebeu de #{from}: #{text}")

        # Avisa ao processo principal que a confirmação de mensagem terminou
        send(main, :printed)
        user(name, main)

      :stop ->
        IO.puts("#{name} saiu do chat.")
    end
  end
end

# Inicia o chat quando o arquivo é executado
Chat.start()
