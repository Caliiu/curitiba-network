const app = {

  open: ({name, wallet, passport, job, phone, maritalStatus, image, coins, blood}) => {
    document.body.style.display = 'flex'

    const fields = {
      name: document.querySelector('[data-field="name"]'),
      passport: document.querySelector('[data-field="passport"]'),
      phone: document.querySelector('[data-field="phone"]'),
      wallet: document.querySelector('[data-field="wallet"]'),
      coins: document.querySelector('[data-field="coins"]'),
      job: document.querySelector('[data-field="job"]'),
      marital: document.querySelector('[data-field="marital"]'),
      blood: document.querySelector('[data-field="blood"]')
    }

    // 🎮 UI NORMAL
    fields.name.textContent = name || 'Desconhecido'
    fields.passport.textContent = passport || '0'
    fields.phone.textContent = phone || '-'
    fields.wallet.textContent = wallet || '0'
    fields.coins.textContent = coins || 0
    fields.job.textContent = job || 'Nao informado'
    fields.marital.textContent = maritalStatus || 'Nao informado'
    fields.blood.textContent = blood || 'Nao informado'

    // 📸 Avatar
    document.getElementById('avatar').src = image || './assets/user.png'

    // 🪪 Foto no RG
    const fotoRG = document.getElementById("rg_foto")
    if (fotoRG) {
      fotoRG.setAttribute("href", image || './assets/user.png')
    }

    // 🔥 Atualiza RG
    this.updateRG({
      name,
      cpf: passport,
      birth: "01/01/2000",
      sex: "M"
    })
  },

  // 🪪 ATUALIZA DADOS DO RG
  updateRG: ({name, cpf, birth, sex}) => {

    const set = (id, value) => {
      const el = document.getElementById(id)
      if (el) el.textContent = value
    }

    set("rg_nome", name || "NÃO INFORMADO")
    set("rg_cpf", cpf || "000.000.000-00")
    set("rg_nascimento", birth || "--/--/----")
    set("rg_sexo", sex || "-")

    // ✍️ ASSINATURA REAL (CURVA)
    const path = this.generateSignaturePath(name)

    const assinaturaEl = document.getElementById("rg_assinatura_path")
    if (assinaturaEl) {
      assinaturaEl.setAttribute("d", path)
    }
  },

  // ✍️ GERA ASSINATURA CURVA (REALISTA)
  generateSignaturePath: (name) => {
    if (!name) return ""

    let x = 280
    let y = 440
    let path = `M ${x} ${y}`

    for (let i = 0; i < name.length; i++) {
      const charCode = name.charCodeAt(i)

      const dx = 8 + (charCode % 12)
      const dy = (charCode % 6) - 3

      x += dx
      y += dy

      path += ` Q ${x - 5} ${y - 10} ${x} ${y}`
    }

    return path
  },

  // 📸 Mugshot FiveM
  generateMugshot: (payload) => {
    document.getElementById('avatar').src = `https://nui-img/${payload}/${payload}`

    const fotoRG = document.getElementById("rg_foto")
    if (fotoRG) {
      fotoRG.setAttribute("href", `https://nui-img/${payload}/${payload}`)
    }
  },

  // 💰 Atualiza coins
  updateCoins: (coins) => {
    const coinsElement = document.querySelector('[data-field="coins"]')
    if (coinsElement) {
      coinsElement.textContent = coins || 0
    }
  }
}

// 📡 EVENTOS NUI
window.addEventListener('message', ({data}) => {
  if (data.action === "open") app.open(data["infos"])
  if (data.action === "close") document.body.style.display = 'none'
  if (data.action === "generateMugshot") app.generateMugshot(data["payload"])
  if (data.action === "updateCoins") app.updateCoins(data["coins"])
})

// 🧪 TESTE LOCAL (fora do FiveM)
if (!window.invokeNative) {
  app.open({
    name: "Carlos Eduardo",
    wallet: "42735",
    passport: "123.456.789-00",
    job: "Police",
    phone: "052-037",
    maritalStatus: "Solteiro(a)",
    image: "./assets/user.png",
    coins: 150,
    blood: "A+"
  })
}