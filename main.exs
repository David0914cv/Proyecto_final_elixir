defmodule Emergencia.Main do
  def main do
    IO.puts("\n==========================================")
    IO.puts("   SISTEMA DE GESTIÓN DE EMERGENCIAS")
    IO.puts("==========================================")

    menu_principal(nil)
  end

  # ==================================================
  # MENÚ PRINCIPAL
  # ==================================================

  defp menu_principal(usuario_actual) do
    IO.puts("")
    mostrar_usuario_actual(usuario_actual)

    IO.puts("""
    MENÚ PRINCIPAL

    1. Usuarios
    2. Zonas
    3. Necesidades
    4. Recursos
    5. Personas y mensajes
    6. Mascotas
    7. Albergues
    0. Salir
    """)

    opcion = pedir_texto("Seleccione una opción: ")
    procesar_opcion(opcion, usuario_actual)
  end

  defp procesar_opcion("1", usuario), do: menu_usuarios(usuario)
  defp procesar_opcion("2", usuario), do: menu_zonas(usuario)
  defp procesar_opcion("3", usuario), do: menu_necesidades(usuario)
  defp procesar_opcion("4", usuario), do: menu_recursos(usuario)
  defp procesar_opcion("5", usuario), do: menu_personas(usuario)
  defp procesar_opcion("6", usuario), do: menu_mascotas(usuario)
  defp procesar_opcion("7", usuario), do: menu_albergues(usuario)

  defp procesar_opcion("0", nil) do
    IO.puts("\nSaliendo del sistema...")
  end

  defp procesar_opcion("0", usuario) do
    Emergencia.UsuarioServer.desconectar(usuario)
    IO.puts("\nSesión cerrada.")
    IO.puts("Saliendo del sistema...")
  end

  defp procesar_opcion(_, usuario) do
    IO.puts("\nOpción inválida.")
    menu_principal(usuario)
  end

  # ==================================================
  # USUARIOS
  # ==================================================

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

    opcion = pedir_texto("Seleccione una opción: ")
    procesar_usuario(opcion, usuario_actual)
  end

  defp procesar_usuario("1", usuario) do
    registrar_usuario()
    menu_usuarios(usuario)
  end

  defp procesar_usuario("2", nil) do
    usuario = conectar_usuario()
    menu_usuarios(usuario)
  end

  defp procesar_usuario("2", usuario) do
    IO.puts("\nYa existe un usuario conectado.")
    menu_usuarios(usuario)
  end

  defp procesar_usuario("3", nil) do
    IO.puts("\nNo hay ningún usuario conectado.")
    menu_usuarios(nil)
  end

  defp procesar_usuario("3", usuario) do
    desconectar_usuario(usuario)
    menu_usuarios(nil)
  end

  defp procesar_usuario("4", usuario) do
    buscar_usuario()
    menu_usuarios(usuario)
  end

  defp procesar_usuario("5", usuario) do
    listar_usuarios()
    menu_usuarios(usuario)
  end

  defp procesar_usuario("6", nil) do
    IO.puts("\nDebe conectarse primero.")
    menu_usuarios(nil)
  end

  defp procesar_usuario("6", usuario) do
    mostrar_actividad(usuario)
    menu_usuarios(usuario)
  end

  defp procesar_usuario("0", usuario), do: menu_principal(usuario)

  defp procesar_usuario(_, usuario) do
    IO.puts("\nOpción inválida.")
    menu_usuarios(usuario)
  end

  defp registrar_usuario do
    username = pedir_texto("Username: ")
    contrasena = pedir_texto("Contraseña: ")
    nombre = pedir_texto("Nombre completo: ")
    rol = pedir_rol()
    zona = pedir_texto("Zona principal: ")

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
        mostrar_error(motivo)
    end
  end

  defp conectar_usuario do
    username = pedir_texto("Username: ")
    contrasena = pedir_texto("Contraseña: ")

    case Emergencia.UsuarioServer.buscar(username) do
      {:ok, _} ->
        case Emergencia.UsuarioServer.conectar(username, contrasena) do
          {:ok, usuario} ->
            IO.puts("\nBienvenido, #{usuario.nombre}.")
            username

          {:error, motivo} ->
            mostrar_error(motivo)
            nil
        end

      {:error, :usuario_no_encontrado} ->
        IO.puts("\nEl usuario no existe. Se registrará automáticamente.")

        nombre = pedir_texto("Nombre completo: ")
        rol = pedir_rol()
        zona = pedir_texto("Zona principal: ")

        case Emergencia.UsuarioServer.conectar_o_registrar(
               username,
               contrasena,
               nombre,
               rol,
               zona
             ) do
          {:ok, usuario} ->
            IO.puts("\nUsuario registrado y conectado.")
            IO.puts("Bienvenido, #{usuario.nombre}.")
            username

          {:error, motivo} ->
            mostrar_error(motivo)
            nil
        end
    end
  end

  defp desconectar_usuario(username) do
    case Emergencia.UsuarioServer.desconectar(username) do
      {:ok, _} -> IO.puts("\nUsuario desconectado correctamente.")
      {:error, motivo} -> mostrar_error(motivo)
    end
  end

  defp buscar_usuario do
    username = pedir_texto("Username: ")

    case Emergencia.UsuarioServer.buscar(username) do
      {:ok, usuario} ->
        IO.inspect(usuario)

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp listar_usuarios do
    case Emergencia.UsuarioServer.listar() do
      [] ->
        IO.puts("\nNo hay usuarios registrados.")

      usuarios ->
        IO.puts("\nUSUARIOS:")

        Enum.each(usuarios, fn usuario ->
          IO.puts(
            "#{usuario.username} | #{usuario.nombre} | " <>
              "#{usuario.rol} | #{usuario.zona} | conectado=#{usuario.conectado}"
          )
        end)
    end
  end

  defp mostrar_actividad(username) do
    case Emergencia.UsuarioServer.listar_actividad(username) do
      {:ok, []} ->
        IO.puts("\nNo hay actividad registrada.")

      {:ok, actividades} ->
        IO.puts("\nACTIVIDAD:")

        Enum.each(actividades, fn actividad ->
          IO.puts("#{actividad.fecha} - #{actividad.descripcion}")
        end)

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  # ==================================================
  # ZONAS
  # ==================================================

  defp menu_zonas(usuario) do
    IO.puts("""

    MENÚ DE ZONAS

    1. Registrar zona
    2. Buscar zona
    3. Listar zonas
    4. Agregar sector
    5. Agregar punto de atención
    6. Contar puntos de atención
    7. Ver estadísticas
    0. Volver
    """)

    opcion = pedir_texto("Seleccione una opción: ")

    case opcion do
      "1" ->
        con_permiso(usuario, :gestionar_zonas, fn ->
          registrar_zona(usuario)
        end)

        menu_zonas(usuario)

      "2" ->
        con_permiso(usuario, :consultar_zonas, fn ->
          buscar_zona(usuario)
        end)

        menu_zonas(usuario)

      "3" ->
        con_permiso(usuario, :consultar_zonas, fn ->
          listar_zonas(usuario)
        end)

        menu_zonas(usuario)

      "4" ->
        con_permiso(usuario, :gestionar_zonas, fn ->
          agregar_sector(usuario)
        end)

        menu_zonas(usuario)

      "5" ->
        con_permiso(usuario, :gestionar_zonas, fn ->
          agregar_punto(usuario)
        end)

        menu_zonas(usuario)

      "6" ->
        con_permiso(usuario, :consultar_zonas, fn ->
          contar_puntos(usuario)
        end)

        menu_zonas(usuario)

      "7" ->
        con_permiso(usuario, :consultar_zonas, fn ->
          estadisticas_zona(usuario)
        end)

        menu_zonas(usuario)

      "0" ->
        menu_principal(usuario)

      _ ->
        IO.puts("\nOpción inválida.")
        menu_zonas(usuario)
    end
  end

  defp registrar_zona(usuario) do
    codigo = pedir_texto("Código: ")
    nombre = pedir_texto("Nombre: ")
    nivel = pedir_nivel()
    afectados = pedir_entero("Cantidad de afectados: ")

    case Emergencia.ZonaServer.registrar(
           codigo,
           nombre,
           nivel,
           afectados
         ) do
      {:ok, _zona} ->
        IO.puts("\nZona registrada correctamente.")
        registrar_actividad(usuario, "Registró la zona #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp buscar_zona(usuario) do
    codigo = pedir_texto("Código de la zona: ")

    case Emergencia.ZonaServer.buscar(codigo) do
      {:ok, zona} ->
        IO.inspect(zona)
        registrar_actividad(usuario, "Consultó la zona #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp listar_zonas(usuario) do
    zonas = Emergencia.ZonaServer.listar()

    Enum.each(zonas, fn zona ->
      IO.puts(
        "#{zona.codigo} | #{zona.nombre} | #{zona.nivel_afectacion} | " <>
          "afectados=#{zona.cantidad_afectados}"
      )
    end)

    registrar_actividad(usuario, "Consultó la lista de zonas")
  end

  defp agregar_sector(usuario) do
    codigo = pedir_texto("Código de zona: ")
    sector = pedir_texto("Nombre del sector: ")

    case Emergencia.ZonaServer.agregar_sector(codigo, sector) do
      {:ok, _} ->
        IO.puts("\nSector agregado.")
        registrar_actividad(usuario, "Agregó el sector #{sector}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp agregar_punto(usuario) do
    codigo = pedir_texto("Código de zona: ")
    sector = pedir_texto("Sector: ")
    punto = pedir_texto("Punto de atención: ")

    case Emergencia.ZonaServer.agregar_punto(codigo, sector, punto) do
      {:ok, _} ->
        IO.puts("\nPunto agregado.")
        registrar_actividad(usuario, "Agregó el punto #{punto}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp contar_puntos(usuario) do
    codigo = pedir_texto("Código de zona: ")

    case Emergencia.ZonaServer.contar_puntos(codigo) do
      {:ok, cantidad} ->
        IO.puts("\nPuntos de atención: #{cantidad}")
        registrar_actividad(usuario, "Consultó puntos de #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp estadisticas_zona(usuario) do
    codigo = pedir_texto("Código de zona: ")

    case Emergencia.ZonaServer.estadisticas(codigo) do
      {:ok, datos} ->
        IO.inspect(datos, label: "Estadísticas")
        registrar_actividad(usuario, "Consultó estadísticas de #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  # ==================================================
  # NECESIDADES
  # ==================================================

  defp menu_necesidades(usuario) do
    IO.puts("""

    MENÚ DE NECESIDADES

    1. Registrar necesidad
    2. Buscar necesidad
    3. Listar necesidades
    4. Listar pendientes
    5. Asignar recurso
    6. Cambiar estado
    0. Volver
    """)

    opcion = pedir_texto("Seleccione una opción: ")

    case opcion do
      "1" ->
        con_permiso_necesidad(usuario, fn ->
          registrar_necesidad(usuario)
        end)

        menu_necesidades(usuario)

      "2" ->
        con_conexion(usuario, fn -> buscar_necesidad() end)
        menu_necesidades(usuario)

      "3" ->
        con_conexion(usuario, fn -> listar_necesidades() end)
        menu_necesidades(usuario)

      "4" ->
        con_conexion(usuario, fn -> listar_pendientes() end)
        menu_necesidades(usuario)

      "5" ->
        con_permiso(usuario, :gestionar_necesidades, fn ->
          asignar_recurso_necesidad(usuario)
        end)

        menu_necesidades(usuario)

      "6" ->
        con_permiso(usuario, :gestionar_necesidades, fn ->
          cambiar_estado_necesidad(usuario)
        end)

        menu_necesidades(usuario)

      "0" ->
        menu_principal(usuario)

      _ ->
        IO.puts("\nOpción inválida.")
        menu_necesidades(usuario)
    end
  end

  defp registrar_necesidad(usuario) do
    tipo = pedir_texto("Tipo (agua, alimentos, medicamentos, etc.): ")
    cantidad = pedir_entero("Cantidad requerida: ")
    prioridad = pedir_texto("Prioridad (critica, alta, media, baja): ")
    zona = pedir_texto("Código/zona: ")
    descripcion = pedir_texto("Descripción: ")

    case Emergencia.NecesidadServer.registrar(
           Emergencia.NecesidadServer,
           tipo,
           cantidad,
           prioridad,
           zona,
           descripcion,
           usuario
         ) do
      {:ok, necesidad} ->
        IO.puts("\nNecesidad registrada con ID #{necesidad.id}.")

        Emergencia.ZonaServer.asociar_necesidad(
          zona,
          necesidad.id
        )

        registrar_actividad(
          usuario,
          "Registró la necesidad #{necesidad.id}"
        )

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp buscar_necesidad do
    id = pedir_texto("ID de necesidad: ")

    case Emergencia.NecesidadServer.obtener(
           Emergencia.NecesidadServer,
           id
         ) do
      {:ok, necesidad} -> IO.inspect(necesidad)
      {:error, motivo} -> mostrar_error(motivo)
    end
  end

  defp listar_necesidades do
    necesidades =
      Emergencia.NecesidadServer.listar(
        Emergencia.NecesidadServer
      )

    mostrar_necesidades(necesidades)
  end

  defp listar_pendientes do
    necesidades =
      Emergencia.NecesidadServer.pendientes(
        Emergencia.NecesidadServer
      )

    mostrar_necesidades(necesidades)
  end

  defp mostrar_necesidades([]) do
    IO.puts("\nNo hay necesidades.")
  end

  defp mostrar_necesidades(necesidades) do
    Enum.each(necesidades, fn n ->
      IO.puts(
        "#{n.id} | #{n.tipo} | cantidad=#{n.cantidad} | " <>
          "prioridad=#{n.prioridad} | zona=#{n.zona} | estado=#{n.estado}"
      )
    end)
  end

  defp asignar_recurso_necesidad(usuario) do
    id = pedir_texto("ID de necesidad: ")
    recurso = pedir_texto("Código del recurso: ")
    cantidad = pedir_entero("Cantidad a asignar: ")

    case Emergencia.NecesidadServer.asignar_recurso(
           Emergencia.NecesidadServer,
           id,
           recurso,
           cantidad
         ) do
      {:ok, necesidad} ->
        IO.puts("\nRecurso asignado.")
        IO.inspect(necesidad)
        registrar_actividad(usuario, "Asignó recurso a #{id}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp cambiar_estado_necesidad(usuario) do
    id = pedir_texto("ID de necesidad: ")
    estado = pedir_estado_necesidad()

    case Emergencia.NecesidadServer.cambiar_estado(
           Emergencia.NecesidadServer,
           id,
           estado
         ) do
      {:ok, necesidad} ->
        IO.puts("\nEstado actualizado.")
        IO.inspect(necesidad)
        registrar_actividad(usuario, "Cambió estado de #{id}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  # ==================================================
  # RECURSOS
  # ==================================================

  defp menu_recursos(usuario) do
    IO.puts("""

    MENÚ DE RECURSOS

    1. Registrar recurso
    2. Buscar recurso
    3. Listar recursos
    4. Registrar entrada
    5. Registrar salida
    6. Transferir recurso
    0. Volver
    """)

    opcion = pedir_texto("Seleccione una opción: ")

    case opcion do
      "1" ->
        con_permiso(usuario, :gestionar_recursos, fn ->
          registrar_recurso(usuario)
        end)

        menu_recursos(usuario)

      "2" ->
        con_conexion(usuario, fn -> buscar_recurso() end)
        menu_recursos(usuario)

      "3" ->
        con_conexion(usuario, fn -> listar_recursos() end)
        menu_recursos(usuario)

      "4" ->
        con_permiso(usuario, :gestionar_recursos, fn ->
          entrada_recurso(usuario)
        end)

        menu_recursos(usuario)

      "5" ->
        con_permiso(usuario, :gestionar_recursos, fn ->
          salida_recurso(usuario)
        end)

        menu_recursos(usuario)

      "6" ->
        con_permiso(usuario, :gestionar_recursos, fn ->
          transferir_recurso(usuario)
        end)

        menu_recursos(usuario)

      "0" ->
        menu_principal(usuario)

      _ ->
        IO.puts("\nOpción inválida.")
        menu_recursos(usuario)
    end
  end

  defp registrar_recurso(usuario) do
    codigo = pedir_texto("Código: ")
    nombre = pedir_texto("Nombre: ")
    categoria = pedir_texto("Categoría: ")
    cantidad = pedir_entero("Cantidad: ")
    unidad = pedir_texto("Unidad: ")
    ubicacion = pedir_texto("Ubicación: ")

    case Emergencia.RecursoServer.registrar(
           Emergencia.RecursoServer,
           codigo,
           nombre,
           categoria,
           cantidad,
           unidad,
           ubicacion
         ) do
      {:ok, recurso} ->
        IO.puts("\nRecurso registrado.")
        IO.inspect(recurso)
        registrar_actividad(usuario, "Registró recurso #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp buscar_recurso do
    codigo = pedir_texto("Código: ")

    case Emergencia.RecursoServer.obtener(
           Emergencia.RecursoServer,
           codigo
         ) do
      {:ok, recurso} -> IO.inspect(recurso)
      {:error, motivo} -> mostrar_error(motivo)
    end
  end

  defp listar_recursos do
    recursos =
      Emergencia.RecursoServer.listar(
        Emergencia.RecursoServer
      )

    if recursos == [] do
      IO.puts("\nNo hay recursos.")
    else
      Enum.each(recursos, fn r ->
        IO.puts(
          "#{r.codigo} | #{r.nombre} | #{r.categoria} | " <>
            "#{r.cantidad} #{r.unidad} | #{r.ubicacion}"
        )
      end)
    end
  end

  defp entrada_recurso(usuario) do
    codigo = pedir_texto("Código: ")
    cantidad = pedir_entero("Cantidad de entrada: ")
    motivo = pedir_texto("Motivo: ")

    case Emergencia.RecursoServer.entrada(
           Emergencia.RecursoServer,
           codigo,
           cantidad,
           motivo
         ) do
      {:ok, recurso} ->
        IO.inspect(recurso)
        registrar_actividad(usuario, "Registró entrada de #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp salida_recurso(usuario) do
    codigo = pedir_texto("Código: ")
    cantidad = pedir_entero("Cantidad de salida: ")
    motivo = pedir_texto("Motivo: ")

    case Emergencia.RecursoServer.salida(
           Emergencia.RecursoServer,
           codigo,
           cantidad,
           motivo
         ) do
      {:ok, recurso} ->
        IO.inspect(recurso)
        registrar_actividad(usuario, "Registró salida de #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp transferir_recurso(usuario) do
    codigo = pedir_texto("Código: ")
    origen = pedir_texto("Centro de origen: ")
    destino = pedir_texto("Centro de destino: ")
    cantidad = pedir_entero("Cantidad: ")

    case Emergencia.RecursoServer.transferir(
           Emergencia.RecursoServer,
           codigo,
           origen,
           destino,
           cantidad
         ) do
      {:ok, resultado} ->
        IO.puts("\nTransferencia realizada.")
        IO.inspect(resultado)
        registrar_actividad(usuario, "Transfirió recurso #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  # ==================================================
  # PERSONAS Y MENSAJES
  # ==================================================

  defp menu_personas(usuario) do
    IO.puts("""

    MENÚ DE PERSONAS Y MENSAJES

    1. Registrar persona
    2. Buscar persona
    3. Listar personas
    4. Actualizar estado
    5. Enviar mensaje
    6. Ver mensajes
    7. Marcar mensaje como entregado
    0. Volver
    """)

    opcion = pedir_texto("Seleccione una opción: ")

    case opcion do
      "1" ->
        con_conexion(usuario, fn -> registrar_persona(usuario) end)
        menu_personas(usuario)

      "2" ->
        con_conexion(usuario, fn -> buscar_persona() end)
        menu_personas(usuario)

      "3" ->
        con_conexion(usuario, fn -> listar_personas() end)
        menu_personas(usuario)

      "4" ->
        con_conexion(usuario, fn -> actualizar_persona(usuario) end)
        menu_personas(usuario)

      "5" ->
        con_conexion(usuario, fn -> enviar_mensaje(usuario) end)
        menu_personas(usuario)

      "6" ->
        con_conexion(usuario, fn -> ver_mensajes() end)
        menu_personas(usuario)

      "7" ->
        con_conexion(usuario, fn -> marcar_mensaje() end)
        menu_personas(usuario)

      "0" ->
        menu_principal(usuario)

      _ ->
        IO.puts("\nOpción inválida.")
        menu_personas(usuario)
    end
  end

  defp registrar_persona(usuario) do
    documento = pedir_texto("Documento: ")
    nombre = pedir_texto("Nombre: ")
    edad = pedir_entero("Edad: ")
    zona = pedir_texto("Zona: ")

    persona =
      struct(Emergencia.Persona,
        documento: documento,
        nombre: nombre,
        edad: edad,
        zona: zona,
        estado: :sin_informacion,
        historial: []
      )

    case Emergencia.PersonaServer.registrar(persona) do
      {:ok, :operacion_exitosa} ->
        IO.puts("\nPersona registrada.")
        registrar_actividad(usuario, "Registró persona #{documento}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp buscar_persona do
    documento = pedir_texto("Documento: ")

    case Emergencia.PersonaServer.consultar(documento) do
      {:ok, persona} -> IO.inspect(persona)
      {:error, motivo} -> mostrar_error(motivo)
    end
  end

  defp listar_personas do
    personas = Emergencia.PersonaServer.listar()

    if personas == [] do
      IO.puts("\nNo hay personas registradas.")
    else
      Enum.each(personas, &IO.inspect/1)
    end
  end

  defp actualizar_persona(usuario) do
    documento = pedir_texto("Documento: ")
    estado = pedir_estado_persona()

    case Emergencia.PersonaServer.actualizar_estado(
           documento,
           estado
         ) do
      {:ok, :operacion_exitosa} ->
        IO.puts("\nEstado actualizado.")
        registrar_actividad(usuario, "Actualizó persona #{documento}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp enviar_mensaje(usuario) do
    remitente = pedir_texto("Documento del remitente: ")
    destinatario = pedir_texto("Documento del destinatario: ")
    contenido = pedir_texto("Mensaje: ")

    case Emergencia.PersonaServer.enviar_mensaje(
           remitente,
           destinatario,
           contenido
         ) do
      {:ok, :operacion_exitosa} ->
        IO.puts("\nMensaje registrado.")
        registrar_actividad(usuario, "Registró un mensaje familiar")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp ver_mensajes do
    documento = pedir_texto("Documento: ")
    mensajes = Emergencia.PersonaServer.mensajes_de(documento)

    if mensajes == [] do
      IO.puts("\nNo hay mensajes.")
    else
      Enum.each(mensajes, fn mensaje ->
        IO.puts(
          "ID=#{mensaje.id} | #{mensaje.remitente} -> " <>
            "#{mensaje.destinatario} | entregado=#{mensaje.entregado}"
        )

        IO.puts("Mensaje: #{mensaje.contenido}")
      end)
    end
  end

  defp marcar_mensaje do
    id = pedir_entero("ID del mensaje: ")

    case Emergencia.PersonaServer.marcar_entregado(id) do
      {:ok, :operacion_exitosa} ->
        IO.puts("\nMensaje marcado como entregado.")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  # ==================================================
  # MASCOTAS
  # ==================================================

  defp menu_mascotas(usuario) do
    IO.puts("""

    MENÚ DE MASCOTAS

    1. Registrar reporte
    2. Buscar reporte
    3. Listar reportes
    4. Buscar coincidencias
    5. Cerrar reporte
    0. Volver
    """)

    opcion = pedir_texto("Seleccione una opción: ")

    case opcion do
      "1" ->
        con_conexion(usuario, fn -> registrar_mascota(usuario) end)
        menu_mascotas(usuario)

      "2" ->
        con_conexion(usuario, fn -> buscar_mascota() end)
        menu_mascotas(usuario)

      "3" ->
        con_conexion(usuario, fn -> listar_mascotas() end)
        menu_mascotas(usuario)

      "4" ->
        con_conexion(usuario, fn -> buscar_coincidencias() end)
        menu_mascotas(usuario)

      "5" ->
        con_conexion(usuario, fn -> cerrar_reporte_mascota(usuario) end)
        menu_mascotas(usuario)

      "0" ->
        menu_principal(usuario)

      _ ->
        IO.puts("\nOpción inválida.")
        menu_mascotas(usuario)
    end
  end

  defp registrar_mascota(usuario) do
    id = pedir_texto("ID del reporte: ")
    tipo = pedir_tipo_mascota()
    especie = pedir_texto("Especie: ")
    nombre = pedir_texto("Nombre (puede dejarlo vacío): ")
    color = pedir_texto("Color: ")
    tamano = pedir_texto("Tamaño: ")
    zona = pedir_texto("Zona: ")
    contacto = pedir_texto("Contacto: ")

    mascota =
      struct(Emergencia.Mascota,
        id: id,
        tipo_reporte: tipo,
        especie: especie,
        nombre: nombre,
        color: color,
        tamano: tamano,
        zona: zona,
        contacto: contacto,
        estado: :activa
      )

    case Emergencia.MascotaServer.registrar(mascota) do
      {:ok, :operacion_exitosa} ->
        IO.puts("\nReporte registrado.")
        registrar_actividad(usuario, "Registró mascota #{id}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp buscar_mascota do
    id = pedir_texto("ID: ")

    case Emergencia.MascotaServer.consultar(id) do
      {:ok, mascota} -> IO.inspect(mascota)
      {:error, motivo} -> mostrar_error(motivo)
    end
  end

  defp listar_mascotas do
    mascotas = Emergencia.MascotaServer.listar()

    if mascotas == [] do
      IO.puts("\nNo hay reportes.")
    else
      Enum.each(mascotas, fn m ->
        IO.puts(
          "#{m.id} | #{m.tipo_reporte} | #{m.especie} | " <>
            "#{m.color} | #{m.zona} | #{m.estado}"
        )
      end)
    end
  end

  defp buscar_coincidencias do
    coincidencias =
      Emergencia.MascotaServer.buscar_coincidencias()

    if coincidencias == [] do
      IO.puts("\nNo se encontraron coincidencias.")
    else
      Enum.each(coincidencias, fn coincidencia ->
        IO.puts(
          "\nPerdida: #{coincidencia.perdida.id} | " <>
            "Encontrada: #{coincidencia.encontrada.id} | " <>
            "Puntaje: #{coincidencia.puntaje}"
        )
      end)
    end
  end

  defp cerrar_reporte_mascota(usuario) do
    id = pedir_texto("ID: ")

    case Emergencia.MascotaServer.cerrar_reporte(id) do
      {:ok, :operacion_exitosa} ->
        IO.puts("\nReporte cerrado.")
        registrar_actividad(usuario, "Cerró reporte de mascota #{id}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  # ==================================================
  # ALBERGUES
  # ==================================================

  defp menu_albergues(usuario) do
    IO.puts("""

    MENÚ DE ALBERGUES

    1. Registrar albergue
    2. Buscar albergue
    3. Listar albergues
    4. Registrar ingreso
    5. Registrar salida
    6. Consultar disponibilidad
    0. Volver
    """)

    opcion = pedir_texto("Seleccione una opción: ")

    case opcion do
      "1" ->
        con_permiso(usuario, :gestionar_albergues, fn ->
          registrar_albergue(usuario)
        end)

        menu_albergues(usuario)

      "2" ->
        con_conexion(usuario, fn -> buscar_albergue() end)
        menu_albergues(usuario)

      "3" ->
        con_conexion(usuario, fn -> listar_albergues() end)
        menu_albergues(usuario)

      "4" ->
        con_permiso(usuario, :gestionar_albergues, fn ->
          ingreso_albergue(usuario)
        end)

        menu_albergues(usuario)

      "5" ->
        con_permiso(usuario, :gestionar_albergues, fn ->
          salida_albergue(usuario)
        end)

        menu_albergues(usuario)

      "6" ->
        con_conexion(usuario, fn -> disponibilidad_albergue() end)
        menu_albergues(usuario)

      "0" ->
        menu_principal(usuario)

      _ ->
        IO.puts("\nOpción inválida.")
        menu_albergues(usuario)
    end
  end

  defp registrar_albergue(usuario) do
    codigo = pedir_texto("Código: ")
    nombre = pedir_texto("Nombre: ")
    zona = pedir_texto("Zona: ")
    capacidad = pedir_entero("Capacidad máxima: ")

    albergue =
      struct(Emergencia.Albergue,
        codigo: codigo,
        nombre: nombre,
        zona: zona,
        capacidad_maxima: capacidad,
        ocupacion: 0,
        personas: MapSet.new()
      )

    case Emergencia.AlbergueServer.registrar(albergue) do
      {:ok, :operacion_exitosa} ->
        IO.puts("\nAlbergue registrado.")

        Emergencia.ZonaServer.asociar_albergue(
          zona,
          codigo
        )

        registrar_actividad(usuario, "Registró albergue #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp buscar_albergue do
    codigo = pedir_texto("Código: ")

    case Emergencia.AlbergueServer.consultar(codigo) do
      {:ok, albergue} -> IO.inspect(albergue)
      {:error, motivo} -> mostrar_error(motivo)
    end
  end

  defp listar_albergues do
    albergues = Emergencia.AlbergueServer.listar()

    if albergues == [] do
      IO.puts("\nNo hay albergues.")
    else
      Enum.each(albergues, fn a ->
        IO.puts(
          "#{a.codigo} | #{a.nombre} | #{a.zona} | " <>
            "ocupación=#{a.ocupacion}/#{a.capacidad_maxima}"
        )
      end)
    end
  end

  defp ingreso_albergue(usuario) do
    codigo = pedir_texto("Código del albergue: ")
    documento = pedir_texto("Documento de la persona: ")

    case Emergencia.AlbergueServer.ingresar(
           codigo,
           documento
         ) do
      {:ok, :operacion_exitosa} ->
        IO.puts("\nIngreso registrado.")
        registrar_actividad(usuario, "Registró ingreso en #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp salida_albergue(usuario) do
    codigo = pedir_texto("Código del albergue: ")
    documento = pedir_texto("Documento: ")

    case Emergencia.AlbergueServer.registrar_salida(
           codigo,
           documento
         ) do
      {:ok, :operacion_exitosa} ->
        IO.puts("\nSalida registrada.")
        registrar_actividad(usuario, "Registró salida de #{codigo}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  defp disponibilidad_albergue do
    codigo = pedir_texto("Código: ")

    case Emergencia.AlbergueServer.disponibilidad(codigo) do
      {:ok, datos} ->
        IO.puts("\n#{datos.nombre}")
        IO.puts("Capacidad: #{datos.capacidad_maxima}")
        IO.puts("Ocupación: #{datos.ocupacion}")
        IO.puts("Disponibles: #{datos.disponibles}")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  # ==================================================
  # PERMISOS Y UTILIDADES
  # ==================================================

  defp con_conexion(nil, _funcion) do
    IO.puts("\nDebe conectarse primero.")
  end

  defp con_conexion(_usuario, funcion) do
    funcion.()
  end

  defp con_permiso(nil, _accion, _funcion) do
    IO.puts("\nDebe conectarse primero.")
  end

  defp con_permiso(usuario, accion, funcion) do
    case Emergencia.UsuarioServer.autorizar(usuario, accion) do
      {:ok, :autorizado} ->
        funcion.()

      {:error, :sin_permisos} ->
        IO.puts("\nNo tiene permisos para realizar esta operación.")

      {:error, motivo} ->
        mostrar_error(motivo)
    end
  end

  # Registrar necesidades puede hacerlo quien tenga permiso
  # de reportar o gestionar necesidades.
  defp con_permiso_necesidad(nil, _funcion) do
    IO.puts("\nDebe conectarse primero.")
  end

  defp con_permiso_necesidad(usuario, funcion) do
    case Emergencia.UsuarioServer.autorizar(
           usuario,
           :gestionar_necesidades
         ) do
      {:ok, :autorizado} ->
        funcion.()

      _ ->
        case Emergencia.UsuarioServer.autorizar(
               usuario,
               :reportar_necesidad
             ) do
          {:ok, :autorizado} ->
            funcion.()

          _ ->
            IO.puts("\nNo tiene permisos para registrar necesidades.")
        end
    end
  end

  defp registrar_actividad(nil, _descripcion), do: :ok

  defp registrar_actividad(usuario, descripcion) do
    Emergencia.UsuarioServer.registrar_actividad(
      usuario,
      descripcion
    )

    :ok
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

  defp mostrar_error(motivo) do
    IO.puts("\nError: #{inspect(motivo)}")
  end

  defp pedir_texto(mensaje) do
    IO.gets(mensaje)
    |> String.trim()
  end

  defp pedir_entero(mensaje) do
    valor = pedir_texto(mensaje)

    case Integer.parse(valor) do
      {numero, ""} ->
        numero

      _ ->
        IO.puts("Debe ingresar un número entero.")
        pedir_entero(mensaje)
    end
  end

  # ==================================================
  # CONVERSIONES
  # ==================================================

  defp pedir_rol do
    IO.puts("""
    1. Ciudadano
    2. Voluntario
    3. Coordinador
    4. Administrador
    """)

    case pedir_texto("Rol: ") do
      "1" -> :ciudadano
      "2" -> :voluntario
      "3" -> :coordinador
      "4" -> :administrador
      _ -> :invalido
    end
  end

  defp pedir_nivel do
    IO.puts("""
    1. Crítico
    2. Alto
    3. Medio
    4. Bajo
    """)

    case pedir_texto("Nivel: ") do
      "1" -> :critico
      "2" -> :alto
      "3" -> :medio
      "4" -> :bajo
      _ -> :invalido
    end
  end

  defp pedir_estado_necesidad do
    IO.puts("""
    1. En atención
    2. Atendida
    3. Cancelada
    """)

    case pedir_texto("Nuevo estado: ") do
      "1" -> :en_atencion
      "2" -> :atendida
      "3" -> :cancelada
      _ -> :invalido
    end
  end

  defp pedir_estado_persona do
    IO.puts("""
    1. Sin información
    2. En búsqueda
    3. Localizada
    4. Atendida
    """)

    case pedir_texto("Nuevo estado: ") do
      "1" -> :sin_informacion
      "2" -> :busqueda
      "3" -> :localizada
      "4" -> :atendida
      _ -> :invalido
    end
  end

  defp pedir_tipo_mascota do
    IO.puts("""
    1. Perdida
    2. Encontrada
    """)

    case pedir_texto("Tipo de reporte: ") do
      "1" -> :perdida
      "2" -> :encontrada
      _ -> :invalido
    end
  end
end

Emergencia.Main.main()
