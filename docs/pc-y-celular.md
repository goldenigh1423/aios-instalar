# Conecta tu PC y tu celular con Orca

Esta guía es para ti. Te lleva paso a paso desde tu VPS ya instalado hasta tener Orca abierto en tu PC y en tu celular.

No hace falta abrir ningún puerto del VPS a Internet. La conexión va por Tailscale, una red privada que une tus equipos.

## 0. Antes de empezar

Necesitas:

- Tu VPS con AIOS ya instalado, con los pasos de `INSTALAR.md` que hiciste con Claude.
- Tu cuenta de Tailscale. Tiene que ser **la misma** que usaste en el VPS.
- Tu PC (Windows, macOS o Linux).
- Tu celular (Android o iPhone).

Al final tendrás Orca abierto en el PC y en el celular, conectados a tu VPS. El VPS no tendrá ningún puerto público.

El orden importa:

1. Tailscale en el PC (sección 1).
2. Tailscale en el celular (sección 2).
3. Orca en el PC (sección 3).
4. Orca en el celular (sección 4).

No pegues ningún enlace hasta tener Tailscale encendido en el PC y en el celular.

## 1. Tailscale en el PC

Descarga Tailscale desde la página oficial: `https://tailscale.com/download`.

### Windows

1. Descarga el instalador de Windows y ábrelo.
2. Abre Tailscale e inicia sesión con **la misma cuenta** que usaste en el VPS.
3. Comprueba que ves el VPS: en la app aparece la máquina con una dirección que empieza por `100.`, por ejemplo `100.x.y.z`.

### macOS

1. Descarga la versión de macOS desde la misma página y ábrela.
2. Inicia sesión con **la misma cuenta** que usaste en el VPS.
3. Comprueba que ves el VPS: en la app aparece la máquina con una dirección `100.x.y.z`.

### Linux

1. En la página oficial, elige tu distribución y sigue sus pasos de instalación.
2. En la terminal, ejecuta `sudo tailscale up`. Saldrá un enlace: ábrelo en el navegador y entra con **la misma cuenta** que usaste en el VPS.
3. Comprueba que ves el VPS con `tailscale status`. Debe aparecer tu VPS con una IP `100.x.y.z`.

## 2. Tailscale en el celular

1. Instala la app **Tailscale** desde la tienda oficial de tu teléfono: App Store en iPhone o Google Play en Android. Los enlaces están en la página de descargas de Tailscale.
2. Ábrela e inicia sesión con **la misma cuenta** que usaste en el VPS.
3. Acepta el permiso de VPN que te pida el teléfono. Tailscale lo necesita para llegar al VPS.
4. Enciende la conexión y comprueba que aparece tu VPS en la lista de máquinas, con una dirección `100.x.y.z`.

Recuerda: Tailscale tiene que estar **encendido** en el celular cada vez que quieras usar Orca.

## 3. Orca en el PC

1. Descarga Orca desde `https://orca.dev/download`. Elige tu sistema: Windows, macOS o Linux.
2. Instálalo y ábrelo.
3. En Orca, abre **Settings** (Ajustes) y entra en **Remote Orca Servers**.
4. Haz clic en **Add server**.
5. En **Access link**, pega el enlace que generaste tú en otra terminal de tu VPS, con `orca-ide pair --address <IP>` (paso 5 de `INSTALAR.md`). Empieza por `orca://pair?…`. No lo pegues en el chat de Claude.
6. Si quieres, escribe un nombre fácil de reconocer, por ejemplo `VPS`.
7. Haz clic en **Add server**.

Cómo saber que funcionó:

- El servidor aparece en la lista con el nombre que le pusiste.
- Si el servidor sale con el aviso **Disconnected** (desconectado), haz clic en **Connect**.
- Si el VPS ya tiene proyectos, los verás en la barra lateral. Si todavía no tiene ninguno, también es normal.

## 4. Orca en el celular

1. Descarga **Orca** desde la App Store (iPhone) o desde Google Play (Android). Si en tu Android no tienes Google Play, en `https://orca.dev/download/android` hay un APK.
2. Ábrela. En la pantalla principal verás dos botones: **Scan code** (escanear código) y **Paste code** (pegar código). La app puede mostrarlos en tu idioma.
3. Genera el enlace para el móvil en otra terminal de tu VPS, fuera de Claude, con `orca-ide pair --mobile --address <IP>`. Te dará un código QR y un enlace `orca://pair?…`.
4. Empareja de una de estas dos formas:
   - Toca **Scan code** y escanea el QR. Si el QR sale en tu PC, escanéalo con el celular.
   - Copia el enlace y toca **Paste code** para pegarlo.
5. Espera unos segundos. Cuando termine, Orca muestra tu VPS.

Si el código ya no funciona, genera otro en tu terminal del VPS (ver la sección 5).

## 5. Si algo falla

| Síntoma | Qué hacer |
|---|---|
| El enlace no conecta | 1. Mira que Tailscale esté **encendido** en el PC y en el celular. 2. Comprueba que los dos usan **la misma cuenta**. 3. Pide a Claude en el VPS que revise `systemctl --user is-active orca-serve`. Debe decir `active`. |
| El enlace ya no vale, o lo perdiste | Genera uno nuevo en otra terminal de tu VPS, fuera de Claude. Para el PC: `orca-ide pair --address <IP>`. Para el celular: `orca-ide pair --mobile --address <IP>`. `<IP>` es la dirección `100.x.y.z` de tu VPS. |
| Crees que alguien vio un enlace | Genera uno nuevo en tu terminal del VPS con `--rotate`, por ejemplo `orca-ide pair --address <IP> --rotate`. Después, revisa los dispositivos (fila siguiente). |
| Quieres quitar un dispositivo | En tu terminal del VPS, ejecuta `orca-ide pair devices`, que muestra cada dispositivo con su ID. Después ejecuta `orca-ide pair revoke <id>` con el ID del dispositivo que quieras quitar. |
| El celular no conecta fuera de casa | Casi siempre es Tailscale, no Orca. Enciende la VPN de Tailscale en el celular, también con datos móviles. |
| En Orca del PC sale **Disconnected** | Haz clic en **Connect**. Si sigue igual, revisa la primera fila. |

## 6. Seguridad

- **El enlace de emparejamiento es una llave.** Quien lo tenga entra en tu Orca. No lo compartas por chat, no lo guardes en notas y no lo fotografíes.
- **Nunca uses `--relay`.** Esta guía no lo necesita. Si alguien o algo te lo propone, di que no.
- **No abras puertos del VPS a Internet.** Orca solo escucha en la IP de Tailscale. Si algo te pide abrir un puerto, para y pregunta.
- **Si pierdes un PC o un celular,** quita ese dispositivo con `orca-ide pair revoke <id>` desde tu terminal del VPS (sección 5).
- **Revisa los dispositivos de vez en cuando** y quita los que ya no uses.
