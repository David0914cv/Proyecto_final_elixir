defmodule Emergencia.ZonaTest do
  use ExUnit.Case

  test "crea una zona válida" do
    assert {:ok, zona} =
             Emergencia.Zona.crear(
               "ZT01",
               "Zona Test",
               :alto,
               100
             )

    assert zona.codigo == "ZT01"
    assert zona.cantidad_afectados == 100
  end

  test "agrega sectores y cuenta puntos recursivamente" do
    {:ok, zona} =
      Emergencia.Zona.crear(
        "ZT02",
        "Zona Recursiva",
        :medio,
        50
      )

    {:ok, zona} =
      Emergencia.Zona.agregar_sector(
        zona,
        "Sector Norte"
      )

    {:ok, zona} =
      Emergencia.Zona.agregar_sector(
        zona,
        "Sector Sur"
      )

    {:ok, zona} =
      Emergencia.Zona.agregar_punto(
        zona,
        "Sector Norte",
        "Hospital"
      )

    {:ok, zona} =
      Emergencia.Zona.agregar_punto(
        zona,
        "Sector Norte",
        "Colegio"
      )

    {:ok, zona} =
      Emergencia.Zona.agregar_punto(
        zona,
        "Sector Sur",
        "Estadio"
      )

    assert Emergencia.Zona.contar_puntos(zona) == 3

    estadisticas =
      Emergencia.Zona.estadisticas(zona)

    assert estadisticas.sectores == 2
    assert estadisticas.puntos_atencion == 3
  end

  test "asocia recursos y necesidades a una zona" do
    {:ok, zona} =
      Emergencia.Zona.crear(
        "ZT03",
        "Zona Asociaciones",
        :bajo,
        20
      )

    {:ok, zona} =
      Emergencia.Zona.asociar_necesidad(zona, "N001")

    {:ok, zona} =
      Emergencia.Zona.asociar_recurso(zona, "R001")

    assert "N001" in zona.necesidades
    assert "R001" in zona.recursos
  end
end
