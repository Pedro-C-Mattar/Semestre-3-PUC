defmodule Chat do
  def start do
    pid1 = spawn(fn -> user("Pedro") end)
    pid2 = spawn(fn -> user("Maria") end)

    loop(pid1, pid2)
  end

  def loop(pid1, pid2) do
    input =
      IO.gets("Digite (Pedro msg / Maria msg / sair): ")
      |> String.trim()

    case input do
      "sair" ->
        send(pid1, :stop)
        send(pid2, :stop)
        IO.puts("Encerrando chat...")

      _ ->
        case String.split(input, " ", parts: 2) do
          ["Pedro", msg] ->
            send(pid2, {:msg, "Pedro", msg})
            loop(pid1, pid2)

          ["Maria", msg] ->
            send(pid1, {:msg, "Maria", msg})
            loop(pid1, pid2)

          _ ->
            IO.puts("Formato inválido! Use: Nome mensagem")
            loop(pid1, pid2)
        end
    end
  end

  def user(name) do
    receive do
      {:msg, from, text} ->
        IO.puts("#{name} recebeu de #{from}: #{text}")
        user(name)

      :stop ->
        IO.puts("#{name} saiu do chat.")
    end
  end
end

Chat.start()
