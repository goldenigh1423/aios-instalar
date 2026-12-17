# Diseño de la bóveda

Esta bóveda es la memoria de los proyectos de AIOS. Cada proyecto tiene su carpeta; lo que se aplica a todos vive en `_comun/`.
El catalogador lee este documento antes de tocar cualquier nodo, así que las reglas de aquí mandan.

## Estructura

```
~/boveda/
  README.md                 qué es la bóveda y cómo se da de alta un proyecto
  _comun/
    DISENO.md               este documento
    skills.md               catálogo de skills disponibles
  <proyecto>/
    _portal.md              puerta de entrada: qué es el proyecto, áreas (una línea cada una) y estado general
    glosario.md             alias → nodo
    areas/<area>.md         resumen del área y lista de sus nodos (una línea descriptiva cada uno)
    nodos/<id>.md           un concepto por archivo (entidad, decisión, proceso, módulo, infraestructura…)
    registro/AAAA-MM-DD.md  turnos crudos de la conversación, por día; los escribe AIOS, no se editan a mano
    tablero.md              vista de las tareas; la genera `aios tarea`, no se edita a mano
```

Tres niveles de lectura: portal → área → nodo. Un agente no debería necesitar más de portal, una área y dos o tres nodos
para responder.

## Formato del nodo

```markdown
---
id: ejemplo-alcance                  # = nombre del archivo, minúsculas-con-guiones
titulo: Alcance del ejemplo
tipo: decision                       # proyecto|area|entidad|decision|proceso|modulo|infra|persona|regla
area: ejemplo
etiquetas: [alcance, fase-1]
resumen: La primera fase cubre solo el alta de usuarios; los pagos quedan para la fase 2.
estado: vigente                      # vigente|superado
vigente_desde: 2026-01-10
reemplaza: []                        # ids de nodos superados por este
reemplazado_por: null
verificado:
  fecha: 2026-01-12
  contra: "repo@abc1234:src/altas.rs:20"
fuentes: ["bitácora 2026-01-10"]
enlaces:
  - a: ejemplo-pagos
    por: qué se cobra y cuándo (fase 2)
---

## Qué es / regla vigente
Texto corto y concreto. Cada hecho verificable lleva su evidencia entre paréntesis:
(repo@commit:ruta:línea), (bitácora AAAA-MM-DD) o (usuario AAAA-MM-DD).

## Historial
- 2025-12-20 → 2026-01-10: la fase 1 incluía pagos (usuario 2025-12-20). Superado por el recorte de alcance.
```

## Reglas

1. **Un hecho vive en un solo nodo.** Los demás nodos enlazan; no se copia.
2. **Enlaces descritos:** cada enlace dice qué hay al otro lado o por qué se relaciona, para decidir si saltar sin abrirlo.
3. **Vigencia:** lo superado no se borra; pasa a `## Historial` con fechas y motivo. Si un concepto entero queda
   superado, su nodo queda con `estado: superado` y `reemplazado_por`.
4. **Verificación:** cada hecho es de una de tres clases:
   - verificado contra el código o el repo (evidencia `repo@commit:ruta:línea`);
   - decisión o hecho del usuario registrado (evidencia `bitácora AAAA-MM-DD` o `usuario AAAA-MM-DD`);
   - no verificable: se marca `(sin verificar)`. Si el código contradice la bitácora, manda el código y se anota.
5. **Tamaño:** un nodo no pasa de unos 5.000 caracteres. Si crece, se divide en nodos más concretos.
6. **Nada de secretos:** ni contraseñas, ni tokens, ni hashes, ni cadenas de conexión, ni enlaces de emparejamiento.
   Solo el nombre de la variable.
7. **Portal y áreas** resumen los nodos (resumen y enlaces); se mantienen cortos y se actualizan al cambiar un nodo.

## Ciclo de vida

- Al guardar: el hecho entra en `registro/` y el catalogador (Haiku) decide a qué nodo va, actualiza el nodo,
  mueve lo superado a Historial y actualiza el área y el portal.
- Periódicamente: revisar que los nodos sigan siendo ciertos frente al código y dividir o fusionar los que hayan crecido o se solapen.
