# 1. Definimos las estructuras base
struct Ciudad
    nombre::String
    coordenadas::NamedTuple{(:lat, :lon),Tuple{Float64,Float64}}
end

# El grafo usa un Diccionario de Diccionarios.
# Mapa: Origen -> (Destino -> Distancia)
struct RedLogistica
    ciudades::Dict{String,Ciudad}
    conexiones::Dict{String,Dict{String,Float64}}
end

# Función constructora para inicializar una red vacía
function RedLogistica()
    return RedLogistica(Dict{String,Ciudad}(), Dict{String,Dict{String,Float64}}())
end

# 2. Funciones para poblar las estructuras
function agregar_ciudad!(red::RedLogistica, nombre::String, lat::Float64, lon::Float64)
    red.ciudades[nombre] = Ciudad(nombre, (lat=lat, lon=lon))
    red.conexiones[nombre] = Dict{String,Float64}() # Inicializamos sus conexiones vacías
end

function agregar_ruta!(red::RedLogistica, origen::String, destino::String, distancia::Float64)
    # Grafo bidireccional
    red.conexiones[origen][destino] = distancia
    red.conexiones[destino][origen] = distancia
end

# 3. Algoritmo de Búsqueda (Dijkstra simplificado) usando varias estructuras
function ruta_mas_corta(red::RedLogistica, inicio::String, meta::String)
    # Diccionario para rastrear la distancia mínima conocida desde el inicio a cada ciudad
    distancias = Dict{String,Float64}(ciudad => Inf for ciudad in keys(red.ciudades))
    distancias[inicio] = 0.0

    # Diccionario para reconstruir el camino
    padres = Dict{String,String}()

    # Set para llevar registro de los nodos ya evaluados (Búsqueda O(1))
    visitados = Set{String}()

    # Nodos pendientes de evaluar (usamos Vector, aunque un PriorityQueue sería más óptimo en redes gigantes)
    no_visitados = collect(keys(red.ciudades))

    while !isempty(no_visitados)
        # Encontrar el nodo no visitado con la distancia mínima actual
        nodo_actual = no_visitados[1]
        for nodo in no_visitados
            if distancias[nodo] < distancias[nodo_actual]
                nodo_actual = nodo
            end
        end

        # Si llegamos a la meta o a un callejón sin salida (infinito), terminamos
        if nodo_actual == meta || distancias[nodo_actual] == Inf
            break
        end

        # Lo removemos de no_visitados y lo agregamos a visitados
        filter!(x -> x != nodo_actual, no_visitados)
        push!(visitados, nodo_actual)

        # Evaluar vecinos utilizando el Diccionario de conexiones
        for (vecino, peso) in red.conexiones[nodo_actual]
            if vecino in visitados
                continue
            end

            nueva_distancia = distancias[nodo_actual] + peso
            if nueva_distancia < distancias[vecino]
                distancias[vecino] = nueva_distancia
                padres[vecino] = nodo_actual
            end
        end
    end

    # Reconstruir la ruta usando un Vector
    ruta_final = Vector{String}()
    nodo_paso = meta
    while haskey(padres, nodo_paso)
        pushfirst!(ruta_final, nodo_paso)
        nodo_paso = padres[nodo_paso]
    end
    pushfirst!(ruta_final, inicio) # Agregar el nodo de inicio

    return ruta_final, distancias[meta]
end

# --- EJECUCIÓN DEL PROGRAMA ---

red_gt = RedLogistica()

# Usamos NamedTuples internamente en la función
agregar_ciudad!(red_gt, "Guatemala", 14.63, -90.52)
agregar_ciudad!(red_gt, "Antigua", 14.55, -90.73)
agregar_ciudad!(red_gt, "Escuintla", 14.30, -90.78)
agregar_ciudad!(red_gt, "Quetzaltenango", 14.83, -91.51)
agregar_ciudad!(red_gt, "Peten", 16.90, -89.90)

agregar_ruta!(red_gt, "Guatemala", "Antigua", 40.0)
agregar_ruta!(red_gt, "Guatemala", "Escuintla", 65.0)
agregar_ruta!(red_gt, "Antigua", "Escuintla", 45.0)
agregar_ruta!(red_gt, "Escuintla", "Quetzaltenango", 130.0)
agregar_ruta!(red_gt, "Guatemala", "Quetzaltenango", 200.0)
agregar_ruta!(red_gt, "Guatemala", "Peten", 500.0)

origen = "Antigua"
destino = "Quetzaltenango"

println("Calculando ruta logística...")
ruta, distancia_total = ruta_mas_corta(red_gt, origen, destino)

println("\nResultado de la Optimización:")
println("Origen: $origen | Destino: $destino")
println("Ruta óptima: ", join(ruta, " -> "))
println("Distancia total: ", distancia_total, " km")