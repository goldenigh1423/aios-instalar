# Bóveda de AIOS

Es la memoria de trabajo de los proyectos: una carpeta por proyecto, con su portal, sus áreas y sus nodos.
Lo que se aplica a todos los proyectos vive en `_comun/` (diseño y catálogo de skills).

Para dar de alta un proyecto:

```sh
aios alta <nombre> <ruta-del-proyecto> --plantillas <carpeta-de-plantillas>
```

Eso añade el proyecto a `aios.toml` y crea su carpeta aquí, con el portal y el glosario. El catalogador de AIOS
mantiene el resto a partir del registro de conversación.
