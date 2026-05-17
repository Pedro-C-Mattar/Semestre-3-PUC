#modulo do Palindromo
defmodule Palindromo do
  #função principal para ler a palavra e chamar as funções
  def main do
    IO.puts("Digite uma palavra:")
    palavra = IO.gets("")
    |> String.trim()

    resultado = Palindromo.verificar(palavra)

    Palindromo.imprimir(resultado)
  end

  #função para verificar se a palavra é um palíndromo
  def verificar(str) do
    str = String.downcase(str)
    str == String.reverse(str)
  end

  #função para imprimir o resultado
  def imprimir(resultado) do
    if resultado do
      IO.puts("A palavra é um palíndromo.")
    else
      IO.puts("A palavra não é um palíndromo.")
    end
  end
end

#chama a função principal para iniciar o programa
Palindromo.main()
