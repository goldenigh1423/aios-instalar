# Instalar AIOS (instrucciones para Claude)

Estas instrucciones son para ti, Claude, que trabajas en el VPS del compañero. Él te ha pasado este enlace y tiene
su cuenta de Claude Code. Háblale siempre en español, en segunda persona del plural, y no hagas nada que no esté aquí.

## Reglas

- **Sin puertos públicos.** Orca escucha solo en la IP de Tailscale. Nunca abras un puerto a Internet ni escuches en `0.0.0.0`.
- **Sin `--relay`** en ningún comando de Orca.
- **Sin Python.** Ni para comprobar nada ni para instalar nada: solo bash, `jq` y los binarios de AIOS.
- **No escribas enlaces ni claves en archivos.** Los enlaces de Tailscale y de emparejamiento de Orca se muestran una vez en el chat y no se guardan en ningún sitio.
- **No toques nada fuera de lo descrito** sin preguntar al compañero.
- **Si un paso falla, para** y cuéntaselo con el mensaje de error. No improvises arreglos.

## Paso 0: comprobar y avisar

Comprueba que el sistema es Linux x86_64 con systemd y que tienes permisos de administrador:

```sh
uname -sm && [ -d /run/systemd/system ] && echo systemd-ok && sudo -n true && echo sudo-ok
```

Comprobación: salen `Linux x86_64`, `systemd-ok` y `sudo-ok`. Si `sudo` pide contraseña, para y dile al compañero
que lo ejecute como root o con sudo sin contraseña.

Después explícale en cinco líneas qué vas a instalar:

1. Paquetes base (`git`, `jq`, `curl`, `ca-certificates`), Tailscale, GitHub CLI (`gh`).
2. El binario `aios` del último Release de su repo, verificado con su suma sha256.
3. El servidor de Orca (`orca-ide`), para conectarse desde Orca PC y Orca móvil.
4. Los ajustes de Claude en modo privado y la bóveda de proyectos, vacía y con su esquema.
5. Dos servicios de usuario: el servidor de Orca y un catalogador nocturno.

Pídele OK. **No sigas sin su respuesta afirmativa.**

## Paso 1: clonar y ejecutar el instalador de apoyo

```sh
if [ -d ~/aios-instalar/.git ]; then git -C ~/aios-instalar pull --ff-only; else git clone https://github.com/goldenigh1423/aios-instalar ~/aios-instalar; fi
```

Comprobación: `~/aios-instalar/instalar.sh` existe y `git -C ~/aios-instalar log -1 --oneline` muestra un commit.

**Antes de ejecutarlo, léelo entero** (`cat ~/aios-instalar/instalar.sh`) y resúmele al compañero lo que hace en
tres líneas. Después:

```sh
bash ~/aios-instalar/instalar.sh
```

Comprobación: termina con `listo: …` (código 0) o con `pendiente: falta el servidor Orca` (código 2). Cada paso dice
`instalado:` o `ya estaba:`. Si sale con código 1, para y cuéntaselo.

El servidor de Orca (`orca-ide`) se baja de la última release de `stablyai/orca` y su suma se comprueba antes de
instalarlo. Si el compañero quiere fijar otra versión, puede exportar `ORCA_SERVER_URL` con la URL de esa release
(p. ej. `…/releases/download/v1.4.313/orca-server-linux-x64.tar.gz`) antes de ejecutar el instalador.

Si sale con código 2, sigue con el paso 2 y el 3, pero **no hagas el paso 4 ni el 5**: sin `orca-ide` no hay servidor
que arrancar ni enlaces que dar. Díselo al compañero y espera su decisión.

Qué decirle: «He instalado los paquetes base, Tailscale, gh y aios» (con lo que realmente haya salido en `instalado:` o `ya estaba:`).

## Paso 2: Tailscale

```sh
sudo tailscale up
```

El comando imprime un enlace de acceso. **Muéstraselo al compañero en el chat una sola vez** y dile que lo abra en su
navegador y entre con **su** cuenta de Tailscale. No guardes ese enlace en ningún archivo ni lo repitas.

Si el comando se queda esperando, déjalo correr: termina cuando el compañero entra. Luego espera la IP:

```sh
for i in $(seq 1 60); do ip="$(tailscale ip -4 2>/dev/null | head -n 1)"; [ -n "$ip" ] && break; sleep 5; done; echo "$ip"
```

Comprobación: la salida es una IP que empieza por `100.` (la red de Tailscale). Si no aparece en unos cinco minutos,
para y pregúntale al compañero.

Qué decirle: «Tu Tailscale está conectado con tu cuenta. Tu IP de Tailscale es `<IP>`» (la IP sí puede aparecer; el enlace, no).

## Paso 3: ajustes, bóveda y servicios de AIOS

```sh
aios instalar --plantillas ~/aios-instalar/plantillas --ip-tailscale <IP>
```

Sustituye `<IP>` por la IP del paso 2. Comprobación: el comando sale con 0 y la salida solo tiene líneas
`creado:`, `ya estaba:`, `mezclado:`, `se deja:` u `omitido:`. Si hay líneas `se deja:` o `omitido:`, **repásalas una
por una con el compañero** y explícale cada una. Una `se deja` significa que ya existía algo suyo y no se ha tocado.

Qué decirle: «Esto es lo que ya tenías y se ha respetado» (las `se deja`) y «esto es lo que falta» (las `omitido`).

## Paso 4: servicios de usuario

```sh
loginctl enable-linger "$USER"
systemctl --user daemon-reload
systemctl --user enable --now orca-serve.service aios-catalogar.timer
```

Comprobaciones:

```sh
systemctl --user is-active orca-serve
ss -ltn | grep 6768
```

La primera debe dar `active`. La segunda debe mostrar el puerto 6768 **solo** en la IP de Tailscale (`100.x.y.z:6768`).
Si aparece en `0.0.0.0:6768`, `*:6768` o cualquier IP que no sea la de Tailscale, para de inmediato: `systemctl --user stop orca-serve` y avísale al compañero.

## Paso 5: conectar Orca PC y Orca móvil

Orca PC:

```sh
orca-ide pair --address <IP>
```

Orca móvil:

```sh
orca-ide pair --mobile --address <IP>
```

Usa siempre `--address <IP>` con la IP del paso 2. **Nunca `--relay`.**

Muestra cada enlace (o QR) **una sola vez** en el chat y avisa de que es una **llave de acceso**: quien la tenga entra
en Orca. No la compartas por chat ni la pegues en ningún sitio. Para Orca PC, el enlace se abre en Orca → Ajustes →
Remote Orca Servers → Add Server. Para el móvil, se escanea el QR desde Orca.

Antes de que pegue ningún enlace, dile al compañero que siga la guía https://github.com/goldenigh1423/aios-instalar/blob/main/docs/pc-y-celular.md y que empiece por las secciones 1 y 2 (Tailscale en el PC y en el celular). Después, que siga las secciones 3 y 4 (Orca en el PC y en el celular).

Comprobación: el compañero confirma que ve el servidor en Orca PC o en el móvil. Si no, para y revisa con él la IP y el estado de `orca-serve`.

## Paso 6 (opcional): GitHub

Pregúntale al compañero si quiere GitHub (issues y Project). Si no quiere, sáltatelo.

`gh auth login` es interactivo: **no lo ejecutes tú**. Dile al compañero que escriba en el chat, tal cual:

```
! gh auth login
```

y que siga las preguntas (HTTPS y su cuenta de GitHub). Comprobación: `gh auth status` muestra su cuenta.

## Paso 7 (opcional): primer proyecto

Pregúntale si quiere dar de alta un proyecto ya. Necesitas su nombre (letras, números, `-` y `_`) y la carpeta donde
trabaja. Si no lo tiene claro, sáltatelo y lo hace luego.

```sh
aios alta <nombre> <ruta> --plantillas ~/aios-instalar/plantillas
```

Comprobación: sale con 0 y la carpeta `~/boveda/<nombre>/` existe con su `_portal.md`.

## Paso 8: resumen y reinicio

Haz un resumen para el compañero con tres bloques:

1. **Instalado:** lo que salió con `instalado:` o `creado:` y los servicios activos.
2. **Respetado:** lo que salió con `ya estaba:` o `se deja:`.
3. **Pendiente u omitido:** lo que salió con `omitido:`, `pendiente` o los pasos que dejaste sin hacer.

Después dile:

> Sal de Claude Code y vuelve a abrirlo, para que carguen los ajustes privados y los hooks. Luego escribe `/status` y
> comprueba que aparece la configuración de AIOS.

Comprobación final que puedes hacer tú: `systemctl --user is-active orca-serve aios-catalogar.timer` debe dar `active` dos veces.
