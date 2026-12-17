# Instalar AIOS (instrucciones para Claude)

Estas instrucciones son para ti, Claude, que trabajas en el VPS del compañero. Él te ha pasado este enlace y tiene
su cuenta de Claude Code. Háblale siempre en español, de tú (segunda persona del singular), y no hagas nada que no esté aquí.

## Reglas

- **Sin puertos públicos.** Orca escucha solo en la IP de Tailscale. Nunca abras un puerto a Internet ni escuches en `0.0.0.0`.
- **Sin `--relay`** en ningún comando de Orca.
- **Sin Python.** Ni para comprobar nada ni para instalar nada: solo bash, `jq` y los binarios de AIOS.
- **Enlaces y claves.** El enlace de acceso de Tailscale caduca solo: puede aparecer en el chat una vez, pero no lo escribas en ningún archivo.
  Los enlaces de emparejamiento de Orca son **llaves de acceso**: **no pasan por Claude**. Los genera el compañero en su propia terminal,
  fuera de Claude (ver paso 5). Tú solo le dices el comando.
- **No toques nada fuera de lo descrito** sin preguntar al compañero. No hagas copias de seguridad por tu cuenta.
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

Lanza `tailscale up` en segundo plano, para que no se quede esperando:

```sh
sudo sh -c 'nohup tailscale up >/dev/null 2>&1 &'
```

Saca el enlace de acceso. Reintenta unos segundos, porque tarda en aparecer:

```sh
for i in $(seq 1 12); do url="$(tailscale status --json 2>/dev/null | jq -r '.AuthURL // empty')"; [ -n "$url" ] && break; sleep 5; done; echo "$url"
```

El campo `AuthURL` está en la salida de `tailscale status --json` (lo he comprobado en la versión 1.106.6 de Tailscale). Si
el campo sale vacío y `tailscale ip -4` ya da una IP, el compañero ya estaba conectado y no hay enlace que dar.

**Obligatorio:** escribe el enlace en tu respuesta al compañero, tal cual y en una sola línea. No basta con que salga en la
salida del comando: él no la ve. No filtres la salida con un `grep` que quite líneas con el enlace.

Si no sale ningún enlace tras el bucle, o no puedes obtenerlo, dile que ejecute `sudo tailscale up` en otra terminal suya,
con SSH a su VPS y fuera de Claude.

Luego espera la IP:

```sh
for i in $(seq 1 60); do ip="$(tailscale ip -4 2>/dev/null | head -n 1)"; [ -n "$ip" ] && break; sleep 5; done; echo "$ip"
```

Comprobación: la salida es una IP que empieza por `100.` (la red de Tailscale). Si no aparece en unos cinco minutos,
para y pregúntale al compañero.

Qué decirle: «Tu Tailscale está conectado con tu cuenta. Tu IP de Tailscale es `<IP>`» (la IP sí puede aparecer; el enlace, solo una vez en el chat).

## Paso 3: ajustes, bóveda y servicios de AIOS

```sh
aios instalar --plantillas ~/aios-instalar/plantillas --ip-tailscale <IP>
```

Sustituye `<IP>` por la IP del paso 2. Comprobación: el comando sale con 0 y la salida solo tiene líneas
`creado:`, `ya estaba:`, `mezclado:`, `se deja:`, `omitido:` o `pendiente a mano:`. Si hay líneas `se deja:` o `omitido:`, **repásalas una
por una con el compañero** y explícale cada una. Una `se deja` significa que ya existía algo suyo y no se ha tocado.

Las líneas `pendiente a mano:` son normales: son las órdenes de systemd y de linger que el paso 4 ejecuta. No hace falta preguntar por ellas.
Las tres salen así:

- `pendiente a mano: systemctl --user daemon-reload`
- `pendiente a mano: systemctl --user enable --now aios-catalogar.timer orca-serve.service`
- `pendiente a mano: loginctl enable-linger $USER (para que los servicios sigan sin sesión abierta)`

**No hagas copias de seguridad por tu cuenta** (ni en `/tmp` ni en otro sitio): `aios instalar` ya guarda la copia de tus ajustes previos en `~/.claude/settings.json.bak-aios` antes de cambiar `settings.json` (si ya existía). Sale como `creado: …settings.json.bak-aios (copia previa)`.

Qué decirle: «Esto es lo que ya tenías y se ha respetado» (las `se deja`) y «esto es lo que falta» (las `omitido`).

## Paso 4: servicios de usuario

Estas órdenes son las líneas `pendiente a mano:` del paso 3:

```sh
loginctl enable-linger "$USER"
systemctl --user daemon-reload
systemctl --user enable --now aios-catalogar.timer orca-serve.service
```

Comprobaciones:

```sh
systemctl --user is-active orca-serve
ss -ltn | grep 6768
```

La primera debe dar `active`. La segunda debe mostrar el puerto 6768 **solo** en la IP de Tailscale (`100.x.y.z:6768`).
Si aparece en `0.0.0.0:6768`, `*:6768` o cualquier IP que no sea la de Tailscale, para de inmediato: `systemctl --user stop orca-serve` y avísale al compañero.

## Paso 5: conectar Orca PC y Orca móvil

**Tú no ejecutes `orca-ide pair`.** Los enlaces de emparejamiento son llaves de acceso: quien los tenga entra en Orca.
Si pasan por el chat, quedan en la transcripción de Claude. Por eso los genera el compañero en su propia terminal, fuera de Claude.

Dile al compañero que abra **otra terminal** con SSH a su VPS. No lo hagas dentro de Claude, ni con `!`, porque la salida también queda en la transcripción.
Los dos comandos, con la IP ya puesta:

```sh
orca-ide pair --address <IP>
orca-ide pair --mobile --address <IP>
```

Usa siempre `--address <IP>` con la IP del paso 2. **Nunca `--relay`.**

Cada comando muestra un enlace (o QR) **una sola vez**. Dile que es una **llave de acceso**: quien la tenga entra en Orca.
Para Orca PC, el enlace se pega en Orca → Ajustes → Remote Orca Servers → Add Server. Para el móvil, se escanea el QR desde Orca.
Que no pegue ningún enlace ni ningún QR en el chat de Claude.

Si el compañero pega un enlace en el chat por error, dile que lo revoque y genere otro, en su terminal fuera de Claude:

- Si ya se usó, mira los dispositivos con `orca-ide pair devices` y quita el suyo con `orca-ide pair revoke <id>`.
- Si no se usó, `orca-ide pair --address <IP> --rotate` reemplaza la oferta sin usar, y el enlace antiguo deja de valer.

Antes de que pegue ningún enlace, dile al compañero que siga la guía https://github.com/goldenigh1423/aios-instalar/blob/main/docs/pc-y-celular.md y que empiece por las secciones 1 y 2 (Tailscale en el PC y en el celular). Después, que siga las secciones 3 y 4 (Orca en el PC y en el celular).

Comprobación: el compañero confirma que ve el servidor en Orca PC o en el móvil. Si no, para y revisa con él la IP y el estado de `orca-serve`.

## Paso 6 (opcional): GitHub

Pregúntale al compañero si quiere GitHub (issues y Project). Si no quiere, sáltatelo.

`gh auth login` es interactivo: **no lo ejecutes tú**. Dile al compañero que escriba en el chat, tal cual:

```
! gh auth login
```

y que siga las preguntas (HTTPS y su cuenta de GitHub). Comprobación: `gh auth status` muestra su cuenta.

## Paso 7 (muy recomendado): primer proyecto

Sin un proyecto dado de alta, AIOS no hace nada: no hay registro de sesiones, ni sesiones efímeras, ni rotación, ni catalogación.
Por eso conviene dar de alta uno ahora, aunque sea de prueba.

Pregúntale si quiere dar de alta un proyecto ya. Necesitas su nombre (letras, números, `-` y `_`) y la carpeta donde
trabaja. Si no lo tiene claro, propón este de ejemplo y pídele OK:

```sh
mkdir -p ~/proyectos/prueba && aios alta prueba ~/proyectos/prueba --plantillas ~/aios-instalar/plantillas
```

Si prefiere no hacerlo ahora, sáltatelo y lo dices en el resumen como pendiente.

Comprobación: sale con 0 y la carpeta `~/boveda/<nombre>/` existe con su `_portal.md`.

## Paso 8 (opcional): endurecer SSH

Este paso protege el VPS, que hoy acepta contraseña y entrada directa de root desde Internet. **Pide OK antes de nada.**
Si el compañero no quiere tocar SSH, sáltatelo y dilo en el resumen.

1. Mira el estado actual:

   ```sh
   sudo sshd -T | grep -Ei '^(passwordauthentication|permitrootlogin|pubkeyauthentication)'
   ```

2. Comprueba que hay al menos una llave en `~/.ssh/authorized_keys`:

   ```sh
   ssh-keygen -lf ~/.ssh/authorized_keys
   ```

   Si no hay ninguna, **para**. Explícale cómo añadir su llave desde su PC y no sigas hasta que la tenga.
   En los comandos de este paso, pon tú `<USUARIO>` (el usuario con el que entra por SSH, el de `whoami`) y `<IP_PUBLICA>`
   (la IP pública de su VPS, la que usa para entrar por SSH) antes de dárselos:

   - Linux o macOS, en su PC: `ssh-keygen -t ed25519` si no tiene llave, y luego `ssh-copy-id -i ~/.ssh/id_ed25519.pub <USUARIO>@<IP_PUBLICA>`.
   - Windows, en PowerShell de su PC (sin `ssh-copy-id`): `Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub | ssh <USUARIO>@<IP_PUBLICA> "cat >> ~/.ssh/authorized_keys"`.

   Esos comandos los ejecuta él en su PC, no tú. Cuando termine, vuelve a comprobar con `ssh-keygen -lf`.

3. Pídele que abra **una sesión SSH nueva** desde su PC con su llave y que confirme que entra **sin contraseña**:

   ```sh
   ssh -o PasswordAuthentication=no <USUARIO>@<IP_PUBLICA>
   ```

   **Sin esa confirmación, no sigas.**

4. Escribe el ajuste. Va en `10-` porque en `sshd_config.d` gana el primer valor leído, y Ubuntu trae `50-cloud-init.conf` con `PasswordAuthentication yes`:

   ```sh
   sudo tee /etc/ssh/sshd_config.d/10-aios-endurecer.conf >/dev/null <<'EOF'
   PasswordAuthentication no
   KbdInteractiveAuthentication no
   PermitRootLogin prohibit-password
   EOF
   ```

5. Valida y recarga. Si `sshd -t` falla, borra el archivo (`sudo rm /etc/ssh/sshd_config.d/10-aios-endurecer.conf`) y para:

   ```sh
   sudo sshd -t && sudo systemctl reload ssh
   ```

   En Ubuntu el servicio se llama `ssh`. En otras distribuciones puede llamarse `sshd`.

6. Comprueba con `sshd -T` que los valores cambiaron:

   ```sh
   sudo sshd -T | grep -Ei '^(passwordauthentication|kbdinteractiveauthentication|permitrootlogin)'
   ```

   Debe salir `passwordauthentication no`, `kbdinteractiveauthentication no` y `permitrootlogin prohibit-password`.
   Pídele que abra **otra** sesión SSH nueva para confirmar que sigue entrando. **No cierres la sesión actual hasta esa confirmación.**

No toques el cortafuegos ni cierres el puerto 22 en este paso.

## Paso 9: resumen y reinicio

Haz un resumen para el compañero con cuatro bloques:

1. **Instalado:** lo que salió con `instalado:` o `creado:` y los servicios activos.
2. **Respetado:** lo que salió con `ya estaba:` o `se deja:`.
3. **Pendiente u omitido:** lo que salió con `omitido:`, `pendiente a mano:` o los pasos que dejaste sin hacer.
4. **Opcionales saltados:** los pasos 6, 7 y 8 que no se hicieron, si los hay.

**Reinicio obligatorio.** Esta sesión de Claude arrancó antes de los ajustes, así que sigue sin el modo privado ni los hooks de AIOS
hasta que se cierre y se vuelva a abrir. Dile al compañero:

> Sal de Claude Code y vuelve a abrirlo, para que carguen los ajustes privados y los hooks. Luego escribe `/status` y
> comprueba que aparece la configuración de AIOS.

Comprobación final que puedes hacer tú: `systemctl --user is-active orca-serve aios-catalogar.timer` debe dar `active` dos veces.
