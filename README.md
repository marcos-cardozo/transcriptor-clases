# Transcriptor de clases

Pega el link de un video de **Vimeo** (por ejemplo, las clases de un curso en Skool) y obtén la transcripción completa en texto, con marcas de tiempo. Después puedes copiarla, descargarla en `.txt` / `.md` o mandarla directo a Claude o ChatGPT con un prompt para resumirla.

- **Gratis y rápido:** usa los subtítulos que el propio video ya trae (unos segundos por video).
- **Varios videos a la vez:** pega muchos links, uno por línea.
- **Respaldo opcional:** si un video no tiene subtítulos, puede transcribir el audio con [Groq](https://console.groq.com) (también gratis, necesitas una clave).

---

## 1. Instalar (una sola vez)

1. **Instala Python** (3.12 o más nuevo) desde [python.org/downloads](https://www.python.org/downloads/).
   En el instalador, **marca la casilla "Add python.exe to PATH"**.
2. **Descarga este proyecto:** botón verde **Code → Download ZIP**, y descomprímelo donde quieras.

## 2. Abrirlo

**En Windows:** haz doble clic en **`Abrir Transcriptor.bat`**.
La primera vez tarda un poco porque instala lo necesario. Después se abre solo el navegador en `http://localhost:5000`.

> Deja abierta la ventana negra mientras lo usas; al cerrarla, el transcriptor se apaga.

**En Mac / Linux:** abre una terminal en la carpeta del proyecto y ejecuta:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

Luego abre `http://localhost:5000` en el navegador.

## 3. Sacar los links de Vimeo de Skool

Skool no muestra el link de Vimeo a simple vista. Para obtenerlo:

1. Entra a la clase (o al curso) en Skool.
2. Pulsa **F12** y abre la pestaña **Consola**.
3. Abre el archivo **`codigo para consola de Skool.txt`**, copia todo su contenido, pégalo en la consola y pulsa Enter.
   (La primera vez Chrome puede pedirte que escribas `allow pasting` / `permitir pegar` antes de dejarte pegar.)
4. Se descarga un `.txt` con el título y el link de cada video.

Puedes pegar ese `.txt` entero en el transcriptor: detecta los links solo e ignora el resto del texto.

## 4. (Opcional) Transcribir videos sin subtítulos

1. Crea una clave gratis en [console.groq.com](https://console.groq.com).
2. Abre `Abrir Transcriptor.bat` con el Bloc de notas.
3. En la línea `rem set GROQ_API_KEY=tu_clave_aqui`, borra el `rem ` del principio y cambia `tu_clave_aqui` por tu clave.
4. Guarda y vuelve a abrir el `.bat`.

> No compartas tu clave ni subas el `.bat` con la clave puesta a ningún sitio público.

---

## Limitaciones

- Solo funciona con videos de **Vimeo**.
- Los videos con protección **DRM** no se pueden transcribir.
- Si los subtítulos del video están "pegados" en la imagen (no se pueden apagar), no cuentan como subtítulos: hace falta la clave de Groq.
- Los subtítulos automáticos de Vimeo pueden tener errores, sobre todo en nombres propios.
- Úsalo solo con contenido al que tengas acceso legítimo.

## Publicarlo en internet (avanzado)

El proyecto incluye `render.yaml` para desplegarlo gratis en [Render](https://render.com): crea un servicio nuevo desde este repositorio y, si quieres el respaldo de Groq, añade la variable de entorno `GROQ_API_KEY`.
