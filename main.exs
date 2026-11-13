defmodule Emergencia.Main do
  def main do
    IO.puts("\n==========================================")
    IO.puts("   SISTEMA DE GESTIÓN DE EMERGENCIAS")
    IO.puts("==========================================")

    # Al iniciar no hay ningún usuario conectado.
    menu_principal(nil)
  end

  # ============================
  # MENÚ PRINCIPAL
  # ============================

  defp menu_principal(usuario_actual) do
    IO.puts("")

    mostrar_usuario_actual(usuario_actual)

    IO.puts("""
    MENÚ PRINCIPAL

    1. Usuarios
    2. Zonas
    3. Necesidades
    4. Recursos
    5. Personas
    6. Mascotas
    7. Albergues
    0. Salir
    """)

    opcion =
      IO.gets("Seleccione una opción: ")
      |> String.trim()

    procesar_opcion(opcion, usuario_actual)
  end

  defp procesar_opcion("1", usuario_actual) do
    menu_usuarios(usuario_actual)
  end

  defp procesar_opcion("2", usuario_actual) do
    menu_zonas(usuario_actual)
  end

  defp procesar_opcion("3", usuario_actual) do
    IO.puts("\nMódulo de necesidades en desarrollo.")
    menu_principal(usuario_actual)
  end

  defp procesar_opcion("4", usuario_actual) do
    IO.puts("\nMódulo de recursos en desarrollo.")
    menu_principal(usuario_actual)
  end

  defp procesar_opcion("5", usuario_actual) do
    IO.puts("\nMódulo de personas en desarrollo.")
    menu_principal(usuario_actual)
  end

  defp procesar_opcion("6", usuario_actual) do
    IO.puts("\nMódulo de mascotas en desarrollo.")
    menu_principal(usuario_actual)
  end

  defp procesar_opcion("7", usuario_actual) do
    IO.puts("\nMódulo de albergues en desarrollo.")
    menu_principal(usuario_actual)
  end

  defp procesar_opcion("0", nil) do
    IO.puts("\nSaliendo del sistema...")
  end

  defp procesar_opcion("0", usuario_actual) do
    Emergencia.UsuarioServer.desconectar(usuario_actual)

    IO.puts("\nSesión cerrada.")
    IO.puts("Saliendo del sistema...")
  end

  defp procesar_opcion(_, usuario_actual) do
    IO.puts("\nOpción inválida.")
    menu_principal(usuario_actual)
  end

  defp mostrar_usuario_actual(nil) do
    IO.puts("Usuario conectado: ninguno\n")
  end

  defp mostrar_usuario_actual(username) do
    case Emergencia.UsuarioServer.buscar(username) do
      {:ok, usuario} ->
        IO.puts(
          "Usuario conectado: #{usuario.nombre} - Rol: #{usuario.rol}\n"
        )

      _ ->
        IO.puts("Usuario conectado: ninguno\n")
    end
  end

  # ============================
  # USUARIOS
  # ============================

  defp menu_usuarios(usuario_actual) do
    IO.puts("""

    MENÚ DE USUARIOS

    1. Registrar usuario
    2. Conectar usuario
    3. Desconectar usuario
    4. Buscar usuario
    5. Listar usuarios
    6. Ver mi actividad
    0. Volver
    """)

    opcion =
      IO.gets("Seleccione una opción: ")
      |> String.trim()

    procesar_usuario(opcion, usuario_actual)
  end

  defp procesar_usuario("1", usuario_actual) do
    registrar_usuario()
    menu_usuarios(usuario_actual)
  end

  defp procesar_usuario("2", nil) do
    nuevo_usuario = conectar_usuario()
    menu_usuarios(nuevo_usuario)
  end

  defp procesar_usuario("2", usuario_actual) do
    IO.puts(
      "\nYa existe un usuario conectado. Debe desconectarlo primero."
    )

    menu_usuarios(usuario_actual)
  end

  defp procesar_usuario("3", nil) do
    IO.puts("\nNo hay ningún usuario conectado.")
    menu_usuarios(nil)
  end

  defp procesar_usuario("3", usuario_actual) do
    desconectar_usuario(usuario_actual)
    menu_usuarios(nil)
  end

  defp procesar_usuario("4", usuario_actual) do
    buscar_usuario()
    menu_usuarios(usuario_actual)
  end

  defp procesar_usuario("5", usuario_actual) do
    listar_usuarios()
    menu_usuarios(usuario_actual)
  end

  defp procesar_usuario("6", nil) do
    IO.puts("\nDebe conectarse primero.")
    menu_usuarios(nil)
  end

  defp procesar_usuario("6", usuario_actual) do
    mostrar_actividad(usuario_actual)
    menu_usuarios(usuario_actual)
  end

  defp procesar_usuario("0", usuario_actual) do
    menu_principal(usuario_actual)
  end

  defp procesar_usuario(_, usuario_actual) do
    IO.puts("\nOpción inválida.")
    menu_usuarios(usuario_actual)
  end

  # ----------------------------
  # Registrar usuario
  # ----------------------------

  defp registrar_usuario do
    username =
      IO.gets("Username: ")
      |> String.trim()

    contrasena =
      IO.gets("Contraseña: ")
      |> String.trim()

    nombre =
      IO.gets("Nombre completo: ")
      |> String.trim()

    rol = pedir_rol()

    zona =
      IO.gets("Zona principal: ")
      |> String.trim()

    case Emergencia.UsuarioServer.registrar(
           username,
           contrasena,
           nombre,
           rol,
           zona
         ) do
      {:ok, usuario} ->
        IO.puts("\nUsuario registrado correctamente.")
        IO.inspect(usuario)

      {:error, motivo} ->
        IO.puts("\nNo se pudo registrar el usuario.")
        IO.puts("Motivo: #{motivo}")
    end
  end

  # ----------------------------
  # Conectar usuario
  # ----------------------------

  defp conectar_usuario do
    username =
      IO.gets("Username: ")
      |> String.trim()

    contrasena =
      IO.gets("Contraseña: ")
      |> String.trim()

    case Emergencia.UsuarioServer.buscar(username) do
      # Si ya existe, solamente valida contraseña.
      {:ok, _usuario} ->
        conectar_usuario_existente(username, contrasena)

      # Si no existe, se registra automáticamente.
      {:error, :usuario_no_encontrado} ->
        registrar_usuario_automaticamente(
          username,
          contrasena
        )
    end
  end

  defp conectar_usuario_existente(username, contrasena) do
    case Emergencia.UsuarioServer.conectar(
           username,
           contrasena
         ) do
      {:ok, usuario} ->
        IO.puts("\nUsuario conectado correctamente.")
        IO.puts("Bienvenido, #{usuario.nombre}.")

        username

      {:error, motivo} ->
        IO.puts("\nNo se pudo conectar el usuario.")
        IO.puts("Motivo: #{motivo}")

        nil
    end
  end

  defp registrar_usuario_automaticamente(
         username,
         contrasena
       ) do
    IO.puts("\nEl usuario no existe.")
    IO.puts("Se realizará el registro automáticamente.\n")

    nombre =
      IO.gets("Nombre completo: ")
      |> String.trim()

    rol = pedir_rol()

    zona =
      IO.gets("Zona principal: ")
      |> String.trim()

    case Emergencia.UsuarioServer.conectar_o_registrar(
           username,
           contrasena,
           nombre,
           rol,
           zona
         ) do
      {:ok, usuario} ->
        IO.puts("\nUsuario registrado y conectado correctamente.")
        IO.puts("Bienvenido, #{usuario.nombre}.")

        username

      {:error, motivo} ->
        IO.puts("\nNo se pudo registrar el usuario.")
        IO.puts("Motivo: #{motivo}")

        nil
    end
  end

  # ----------------------------
  # Desconectar
  # ----------------------------

  defp desconectar_usuario(username) do
    case Emergencia.UsuarioServer.desconectar(username) do
      {:ok, usuario} ->
        IO.puts(
          "\n#{usuario.nombre} se desconectó correctamente."
        )

      {:error, motivo} ->
        IO.puts("\nNo se pudo desconectar el usuario.")
        IO.puts("Motivo: #{motivo}")
    end
  end

  # ----------------------------
  # Buscar
  # ----------------------------

  defp buscar_usuario do
    username =
      IO.gets("Username: ")
      |> String.trim()

    case Emergencia.UsuarioServer.buscar(username) do
      {:ok, usuario} ->
        IO.puts("\nUsuario encontrado:")
        IO.inspect(usuario)

      {:error, motivo} ->
        IO.puts("\nNo se encontró el usuario.")
        IO.puts("Motivo: #{motivo}")
    end
  end

  # ----------------------------
  # Listar
  # ----------------------------

  defp listar_usuarios do
    usuarios = Emergencia.UsuarioServer.listar()

    if usuarios == [] do
      IO.puts("\nNo hay usuarios registrados.")
    else
      IO.puts("\nUsuarios registrados:")

      Enum.each(usuarios, fn usuario ->
        estado =
          if usuario.conectado do
            "Conectado"
          else
            "Desconectado"
          end

        IO.puts(
          "#{usuario.username} - #{usuario.nombre} - " <>
            "#{usuario.rol} - #{usuario.zona} - #{estado}"
        )
      end)
    end
  end

  # ----------------------------
  # Actividad
  # ----------------------------

  defp mostrar_actividad(username) do
    case Emergencia.UsuarioServer.listar_actividad(username) do
      {:ok, []} ->
        IO.puts("\nNo hay actividad registrada.")

      {:ok, actividades} ->
        IO.puts("\nACTIVIDAD DEL USUARIO:")

        Enum.each(actividades, fn actividad ->
          IO.puts(
            "#{actividad.fecha} - #{actividad.descripcion}"
          )
        end)

      {:error, motivo} ->
        IO.puts("\nNo se pudo consultar la actividad.")
        IO.puts("Motivo: #{motivo}")
    end
  end

  defp pedir_rol do
    IO.puts("""
    Roles disponibles:
    1. Ciudadano
    2. Voluntario
    3. Coordinador
    4. Administrador
    """)

    IO.gets("Seleccione el rol: ")
    |> String.trim()
    |> convertir_rol()
  end

  defp convertir_rol("1"), do: :ciudadano
  defp convertir_rol("2"), do: :voluntario
  defp convertir_rol("3"), do: :coordinador
  defp convertir_rol("4"), do: :administrador
  defp convertir_rol(_), do: :invalido

  # ============================
  # ZONAS
  # ============================

  defp menu_zonas(usuario_actual) do
    IO.puts("""

    MENÚ DE ZONAS

    1. Registrar zona
    2. Buscar zona
    3. Listar zonas
    4. Agregar sector
    5. Agregar punto de atención
    6. Contar puntos de atención
    7. Ver estadísticas de zona
    0. Volver
    """)

    opcion =
      IO.gets("Seleccione una opción: ")
      |> String.trim()

    procesar_zona(opcion, usuario_actual)
  end

  # Registrar zona requiere permiso de gestión.
  defp procesar_zona("1", usuario_actual) do
    con_permiso(
      usuario_actual,
      :gestionar_zonas,
      fn ->
        registrar_zona(usuario_actual)
      end
    )

    menu_zonas(usuario_actual)
  end

  # Buscar requiere permiso de consulta.
  defp procesar_zona("2", usuario_actual) do
    con_permiso(
      usuario_actual,
      :consultar_zonas,
      fn ->
        buscar_zona(usuario_actual)
      end
    )

    menu_zonas(usuario_actual)
  end

  # Listar requiere permiso de consulta.
  defp procesar_zona("3", usuario_actual) do
    con_permiso(
      usuario_actual,
      :consultar_zonas,
      fn ->
        listar_zonas(usuario_actual)
      end
    )

    menu_zonas(usuario_actual)
  end

  # Agregar sector requiere permiso de gestión.
  defp procesar_zona("4", usuario_actual) do
    con_permiso(
      usuario_actual,
      :gestionar_zonas,
      fn ->
        agregar_sector(usuario_actual)
      end
    )

    menu_zonas(usuario_actual)
  end

  # Agregar punto requiere permiso de gestión.
  defp procesar_zona("5", usuario_actual) do
    con_permiso(
      usuario_actual,
      :gestionar_zonas,
      fn ->
        agregar_punto(usuario_actual)
      end
    )

    menu_zonas(usuario_actual)
  end

  # Contar es solamente una consulta.
  defp procesar_zona("6", usuario_actual) do
    con_permiso(
      usuario_actual,
      :consultar_zonas,
      fn ->
        contar_puntos(usuario_actual)
      end
    )

    menu_zonas(usuario_actual)
  end

  # Estadísticas también son una consulta.
  defp procesar_zona("7", usuario_actual) do
    con_permiso(
      usuario_actual,
      :consultar_zonas,
      fn ->
        mostrar_estadisticas(usuario_actual)
      end
    )

    menu_zonas(usuario_actual)
  end

  defp procesar_zona("0", usuario_actual) do
    menu_principal(usuario_actual)
  end

  defp procesar_zona(_, usuario_actual) do
    IO.puts("\nOpción inválida.")
    menu_zonas(usuario_actual)
  end

  # ============================
  # CONTROL DE PERMISOS
  # ============================

  defp con_permiso(nil, _accion, _funcion) do
    IO.puts("\nDebe conectarse antes de realizar esta operación.")
  end

  defp con_permiso(username, accion, funcion) do
    case Emergencia.UsuarioServer.autorizar(
           username,
           accion
         ) do
      {:ok, :autorizado} ->
        funcion.()

      {:error, :sin_permisos} ->
        IO.puts(
          "\nNo tiene permisos para realizar esta operación."
        )

      {:error, :usuario_no_conectado} ->
        IO.puts("\nEl usuario no está conectado.")

      {:error, motivo} ->
        IO.puts("\nNo se pudo autorizar la operación.")
        IO.puts("Motivo: #{motivo}")
    end
  end

  # ============================
  # OPERACIONES DE ZONA
  # ============================

  defp registrar_zona(username) do
    codigo =
      IO.gets("Código de la zona: ")
      |> String.trim()

    nombre =
      IO.gets("Nombre de la zona: ")
      |> String.trim()

    IO.puts("""
    Nivel de afectación:
    1. Crítico
    2. Alto
    3. Medio
    4. Bajo
    """)

    nivel =
      IO.gets("Seleccione el nivel: ")
      |> String.trim()
      |> convertir_nivel()

    cantidad_afectados =
      IO.gets("Cantidad de afectados: ")
      |> String.trim()

    case Integer.parse(cantidad_afectados) do
      {cantidad, ""} ->
        case Emergencia.ZonaServer.registrar(
               codigo,
               nombre,
               nivel,
               cantidad
             ) do
          {:ok, zona} ->
            IO.puts("\nZona registrada correctamente.")
            IO.inspect(zona)

            Emergencia.UsuarioServer.registrar_actividad(
              username,
              "Registró la zona #{codigo}"
            )

          {:error, motivo} ->
            IO.puts("\nNo se pudo registrar la zona.")
            IO.puts("Motivo: #{motivo}")
        end

      _ ->
        IO.puts(
          "\nLa cantidad de afectados debe ser un número entero."
        )
    end
  end

  defp buscar_zona(username) do
    codigo =
      IO.gets("Código de la zona: ")
      |> String.trim()

    case Emergencia.ZonaServer.buscar(codigo) do
      {:ok, zona} ->
        IO.puts("\nZona encontrada:")
        IO.inspect(zona)

        Emergencia.UsuarioServer.registrar_actividad(
          username,
          "Consultó la zona #{codigo}"
        )

      {:error, motivo} ->
        IO.puts("\nNo se encontró la zona.")
        IO.puts("Motivo: #{motivo}")
    end
  end

  defp listar_zonas(username) do
    zonas = Emergencia.ZonaServer.listar()

    if zonas == [] do
      IO.puts("\nNo hay zonas registradas.")
    else
      IO.puts("\nZonas registradas:")

      Enum.each(zonas, fn zona ->
        IO.puts(
          "#{zona.codigo} - #{zona.nombre} - " <>
            "#{zona.nivel_afectacion} - " <>
            "Afectados: #{zona.cantidad_afectados}"
        )
      end)
    end

    Emergencia.UsuarioServer.registrar_actividad(
      username,
      "Consultó la lista de zonas"
    )
  end

  defp agregar_sector(username) do
    codigo =
      IO.gets("Código de la zona: ")
      |> String.trim()

    sector =
      IO.gets("Nombre del sector: ")
      |> String.trim()

    case Emergencia.ZonaServer.agregar_sector(
           codigo,
           sector
         ) do
      {:ok, _zona} ->
        IO.puts("\nSector agregado correctamente.")

        Emergencia.UsuarioServer.registrar_actividad(
          username,
          "Agregó el sector #{sector} a la zona #{codigo}"
        )

      {:error, motivo} ->
        IO.puts("\nNo se pudo agregar el sector.")
        IO.puts("Motivo: #{motivo}")
    end
  end

  defp agregar_punto(username) do
    codigo =
      IO.gets("Código de la zona: ")
      |> String.trim()

    sector =
      IO.gets("Nombre del sector: ")
      |> String.trim()

    punto =
      IO.gets("Nombre del punto de atención: ")
      |> String.trim()

    case Emergencia.ZonaServer.agregar_punto(
           codigo,
           sector,
           punto
         ) do
      {:ok, _zona} ->
        IO.puts(
          "\nPunto de atención agregado correctamente."
        )

        Emergencia.UsuarioServer.registrar_actividad(
          username,
          "Agregó el punto #{punto} al sector #{sector}"
        )

      {:error, motivo} ->
        IO.puts("\nNo se pudo agregar el punto.")
        IO.puts("Motivo: #{motivo}")
    end
  end

  defp contar_puntos(username) do
    codigo =
      IO.gets("Código de la zona: ")
      |> String.trim()

    case Emergencia.ZonaServer.contar_puntos(codigo) do
      {:ok, cantidad} ->
        IO.puts(
          "\nCantidad de puntos de atención: #{cantidad}"
        )

        Emergencia.UsuarioServer.registrar_actividad(
          username,
          "Consultó los puntos de atención de la zona #{codigo}"
        )

      {:error, motivo} ->
        IO.puts("\nNo se pudo realizar el conteo.")
        IO.puts("Motivo: #{motivo}")
    end
  end

  defp mostrar_estadisticas(username) do
    codigo =
      IO.gets("Código de la zona: ")
      |> String.trim()

    case Emergencia.ZonaServer.estadisticas(codigo) do
      {:ok, estadisticas} ->
        IO.puts("\nESTADÍSTICAS DE LA ZONA")
        IO.puts("Personas afectadas: #{estadisticas.afectados}")
        IO.puts("Sectores: #{estadisticas.sectores}")

        IO.puts(
          "Puntos de atención: #{estadisticas.puntos_atencion}"
        )

        IO.puts(
          "Necesidades asociadas: #{estadisticas.necesidades}"
        )

        IO.puts(
          "Recursos asociados: #{estadisticas.recursos}"
        )

        IO.puts(
          "Albergues asociados: #{estadisticas.albergues}"
        )

        IO.puts(
          "Reportes asociados: #{estadisticas.reportes}"
        )

        Emergencia.UsuarioServer.registrar_actividad(
          username,
          "Consultó las estadísticas de la zona #{codigo}"
        )

      {:error, motivo} ->
        IO.puts("\nNo se pudieron consultar las estadísticas.")
        IO.puts("Motivo: #{motivo}")
    end
  end

  defp convertir_nivel("1"), do: :critico
  defp convertir_nivel("2"), do: :alto
  defp convertir_nivel("3"), do: :medio
  defp convertir_nivel("4"), do: :bajo
  defp convertir_nivel(_), do: :invalido
end

Emergencia.Main.main()
