const jokeStatus = document.querySelector("#joke-status");
const jokeContent = document.querySelector("#joke-content");
const foxStatus = document.querySelector("#fox-status");
const foxImage = document.querySelector("#fox-image");
const refreshAllButton = document.querySelector("#refresh-all");
const refreshButtons = document.querySelectorAll("[data-refresh]");

function setBusy(target, isBusy) {
  if (target) {
    target.disabled = isBusy;
  }
}

async function loadJoke() {
  jokeStatus.textContent = "Consultando JokeAPI...";
  jokeContent.textContent = "";

  try {
    const response = await fetch("/api/joke");
    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`);
    }

    const payload = await response.json();
    jokeStatus.textContent = payload.category ? `Categoría: ${payload.category}` : "Listo";
    jokeContent.textContent = payload.joke;
  } catch (error) {
    jokeStatus.textContent = "Error al consultar JokeAPI";
    jokeContent.textContent = "No se pudo cargar el chiste. Intenta nuevamente.";
    console.error(error);
  }
}

async function loadFox() {
  foxStatus.textContent = "Consultando RandomFox...";
  foxImage.removeAttribute("src");

  try {
    const response = await fetch("/api/fox");
    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`);
    }

    const payload = await response.json();
    foxStatus.textContent = "Imagen cargada";
    foxImage.src = payload.image;
  } catch (error) {
    foxStatus.textContent = "Error al consultar RandomFox";
    foxImage.alt = "No fue posible cargar la imagen del zorro";
    console.error(error);
  }
}

async function refreshAll() {
  setBusy(refreshAllButton, true);
  refreshButtons.forEach((button) => setBusy(button, true));

  await Promise.all([loadJoke(), loadFox()]);

  setBusy(refreshAllButton, false);
  refreshButtons.forEach((button) => setBusy(button, false));
}

refreshAllButton.addEventListener("click", refreshAll);

refreshButtons.forEach((button) => {
  button.addEventListener("click", async () => {
    const target = button.dataset.refresh;
    setBusy(button, true);

    if (target === "joke") {
      await loadJoke();
    }

    if (target === "fox") {
      await loadFox();
    }

    setBusy(button, false);
  });
});

refreshAll();

