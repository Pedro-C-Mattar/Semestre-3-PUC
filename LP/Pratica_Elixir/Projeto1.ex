#modulo para calcular a multiplicação de dois números
defmodule Calcular do
  #função principal para ler os números e chamar as funções
  def main do
    n1 = IO.gets("Digite o primeiro número: ")
    |> String.trim()
    |> String.to_integer()

    n2 = IO.gets("Digite o segundo número: ")
    n2 = String.trim(n2)
    n2 = String.to_integer(n2)

    resultado = Calcular.multipliply(n1, n2)
    Calcular.imprimir(resultado)
  end

  #função para multiplicar os números
  def multipliply(n1, n2) do
    n1 * n2
  end

  #função para imprimir o resultado
  def imprimir(resultado) do
      IO.puts("O resultado da multiplicação é: #{resultado}")
  end
end

#chama a função principal para iniciar o programa
Calcular.main()
