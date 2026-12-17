# AIOS: instalador

AIOS da memoria externa a las sesiones de Claude Code: las conversaciones se guardan, se resumen en una bóveda
de proyectos y se retoman sin perder el hilo. Corre en tu propio servidor (VPS) y se conecta a tu PC y a tu
celular a través de Tailscale, sin puertos abiertos a Internet.

## Para quién es

Para quien ya usa Claude Code y quiere tener AIOS en su propio VPS, con sus propias cuentas.

## Qué hace falta

1. Un VPS con Ubuntu o Debian (x86_64), con systemd y permisos de administrador.
2. Claude Code instalado en ese VPS, con tu cuenta: instálalo con el instalador oficial de Anthropic y entra con `/login`.

## Cómo se instala

Dale a tu Claude de ese VPS esta única instrucción:

```
Instala AIOS siguiendo https://github.com/goldenigh1423/aios-instalar/blob/main/INSTALAR.md
```

Claude leerá las instrucciones, te dirá qué va a instalar y te pedirá OK antes de tocar nada. Los pasos
con datos tuyos (tu cuenta de Tailscale, tu conexión con Orca) los haces tú en tu navegador o en tu PC.

Después: conecta tu PC y tu celular → `docs/pc-y-celular.md`.

El código del motor no se publica aquí: este repo solo contiene las instrucciones, el instalador de
apoyo y las plantillas. El binario `aios` se descarga del último Release.
