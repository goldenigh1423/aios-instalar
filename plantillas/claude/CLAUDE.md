# Instrucciones generales de AIOS

Estas instrucciones valen para todas las sesiones de esta máquina. Lo específico de cada proyecto va en su ficha de rol.

## Idioma
- Responde siempre en español, con acentos y signos de puntuación correctos.

## Memoria
- La memoria de trabajo es la bóveda: `~/boveda`, con una carpeta por proyecto. La memoria automática de Claude está apagada.
- Lo que el usuario decida se anota en la bóveda en el momento, con fecha y fuente (`usuario AAAA-MM-DD`).
- Las sesiones son efímeras: no des por hecho lo que no está en la bóveda ni en los últimos turnos. Búscalo o pregunta.

## Código y herramientas
- Nada de Python: está bloqueado en esta máquina. El código se escribe en Rust.
- Los chequeos rápidos se hacen con bash y `jq`.
- Los archivos de datos (JSON, Markdown) se escriben directamente, sin scripts generadores.

## Publicar
- `git push`, abrir PR y hacer merge solo con el OK explícito del usuario, dado en ese momento.
- No borres ramas, releases ni repositorios sin preguntar.

## Secretos
- Nunca escribas credenciales, tokens, claves ni enlaces de emparejamiento en la bóveda, en el registro ni en archivos del proyecto.
- Si hace falta un secreto, pide que se guarde fuera (variable de entorno o gestor del usuario) y di solo el nombre de la variable.

## Trabajo
- Antes de tocar algo que no te pidieron, pregunta.
- Si una herramienta falla, cuéntalo tal cual. No improvises un arreglo grande sin avisar.
