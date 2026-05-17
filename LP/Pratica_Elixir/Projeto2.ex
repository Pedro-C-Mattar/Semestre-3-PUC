#modulo do Buuble Sort
defmodule BubbleSort do
  #função principal para ler os números e chamar as funções
  def main do
    IO.puts("Digite números separados por espaço:")

    lista = IO.gets("")
      |> String.trim()
      |> String.split(" ")
      |> Enum.map(fn x -> String.to_integer(x) end)

    lista_ordenada = BubbleSort.ordenar(lista)

    BubbleSort.imprimir(lista_ordenada)
  end

  # Controlador do bubble sort
  def ordenar(lista) do
    bubble(lista, length(lista))
  end
  # Fim das passadas
  def bubble(lista, 0) do
    lista
  end
  # Passada na lista
  def bubble(lista, n) do
    bubble(passar(lista), n - 1)
  end
  # Passada com troca
  def passar([a, b | t]) when a > b do
    [b | passar([a | t])]
  end
  # Passada sem troca
  def passar([a, b | t]) do
    [a | passar([b | t])]
  end

  # Caso base para a função de passar
  def passar(lista) do
    lista
  end

  def imprimir(lista) do
    IO.puts("Lista ordenada: #{Enum.join(lista, " ")}")
  end

end

#chama a função principal para iniciar o programa
BubbleSort.main()
