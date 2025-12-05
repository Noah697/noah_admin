// ========================================
// ADMIN PANEL V2 - SCRIPT.JS
// ========================================

let panelConfig = {};
let currentPlayers = [];
let selectedPlayer = null;
let currentTheme = 'dark';

// ========================================
// INITIALIZATION
// ========================================
document.addEventListener('DOMContentLoaded', () => {
    initializePanel();
    setupEventListeners();
});

function initializePanel() {
    // Tab Switching
    document.querySelectorAll('.menu-item').forEach(item => {
        item.addEventListener('click', () => switchTab(item.dataset.tab));
    });

    // Category Switching
    document.querySelectorAll('.category-btn').forEach(btn => {
        btn.addEventListener('click', () => switchCategory(btn));
    });

    // Theme Switching
    document.querySelectorAll('.theme-btn').forEach(btn => {
        btn.addEventListener('click', () => switchTheme(btn.dataset.theme));
    });

    // Time Slider
    const timeSlider = document.getElementById('time-slider');
    if (timeSlider) {
        timeSlider.addEventListener('input', (e) => {
            const hour = e.target.value.padStart(2, '0');
            document.getElementById('time-display').textContent = `${hour}:00`;
        });
    }

    // Player Search
    const searchInput = document.getElementById('player-search');
    if (searchInput) searchInput.addEventListener('input', filterPlayers);

    // Initialize vehicle, weapon, weather grids
    initializeVehicleGrid('police');
    initializeWeaponGrid('pistols');
    initializeWeatherGrid();
}

function setupEventListeners() {
    // ESC key to close panel
    document.addEventListener('keydown', (e) => {
        if(e.key === 'Escape') closePanel();
    });

    // Listen to messages from Lua/FiveM
    window.addEventListener('message', (event) => {
        const data = event.data;
        switch(data.type) {
            case 'toggle':
                togglePanel(data.open, data.config);
                break;
            case 'updatePlayers':
                updatePlayerList(data.players);
                break;
            case 'notification':
                showNotification(data.message, data.notifType);
                break;
        }
    });
}

// ========================================
// PANEL CONTROL
// ========================================
function togglePanel(open, config) {
    const panel = document.getElementById('admin-panel');
    if (!panel) return;

    if (open) {
        panelConfig = config;
        document.getElementById('panel-title').textContent = config.panelName || 'Admin Panel V2';
        setCSSVariables(config.colors);

        panel.classList.remove('hidden');
        setTimeout(() => panel.classList.add('active'), 10);

        setNuiFocus(true);
    } else {
        closePanel();
    }
}

function closePanel() {
    const panel = document.getElementById('admin-panel');
    if (!panel) return;

    panel.classList.remove('active');
    setTimeout(() => panel.classList.add('hidden'), 300);

    setNuiFocus(false);
}

function setCSSVariables(colors = {}) {
    if (!colors) return;
    const root = document.documentElement;
    Object.keys(colors).forEach(key => {
        root.style.setProperty(`--${key}`, colors[key]);
    });
}

// ========================================
// NUI FOCUS + CURSOR HANDLING
// ========================================
function setNuiFocus(focus) {
    // Inform Lua/FiveM
    fetch(`https://${GetParentResourceName()}/focus`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ focus })
    });

    // Cursor sichtbar / versteckt
    document.body.style.cursor = focus ? 'default' : 'none';
}

// ========================================
// TAB SYSTEM
// ========================================
function switchTab(tabName) {
    document.querySelectorAll('.menu-item').forEach(item => {
        item.classList.toggle('active', item.dataset.tab === tabName);
    });
    document.querySelectorAll('.tab-content').forEach(content => {
        content.classList.toggle('active', content.id === tabName);
    });
}

// ========================================
// PLAYER MANAGEMENT
// ========================================
function updatePlayerList(players) {
    currentPlayers = players;
    document.getElementById('player-count').textContent = players.length;

    const list = document.getElementById('player-list');
    list.innerHTML = '';
    players.forEach(player => list.appendChild(createPlayerCard(player)));
}

function createPlayerCard(player) {
    const card = document.createElement('div');
    card.className = 'player-card';
    card.onclick = ()=>openPlayerModal(player);

    const initial = player.name.charAt(0).toUpperCase();
    const pingClass = player.ping < 50 ? 'success' : player.ping < 100 ? 'warning' : 'danger';

    card.innerHTML = `
        <div class="player-info">
            <div class="player-avatar">${initial}</div>
            <div class="player-details">
                <h4>${player.name}</h4>
                <p>ID: ${player.id} | Steam: ${player.steamId||'N/A'}</p>
            </div>
        </div>
        <div class="player-ping" style="background: var(--${pingClass})">${player.ping}ms</div>
    `;
    return card;
}

function filterPlayers() {
    const term = document.getElementById('player-search').value.toLowerCase();
    const filtered = currentPlayers.filter(p=>p.name.toLowerCase().includes(term) || p.id.toString().includes(term));

    const list = document.getElementById('player-list');
    list.innerHTML = '';
    filtered.forEach(player=>list.appendChild(createPlayerCard(player)));
}

// ========================================
// PLAYER ACTIONS
// ========================================
function openPlayerModal(player){
    selectedPlayer = player;
    document.getElementById('modal-player-name').textContent = `${player.name} (ID: ${player.id})`;
    document.getElementById('player-modal').classList.remove('hidden');
}

function closePlayerModal(){
    document.getElementById('player-modal').classList.add('hidden');
    selectedPlayer = null;
}

// Beispielaktionen
function kickPlayer(){if(!selectedPlayer) return; sendNUIMessage('kickPlayer',{id:selectedPlayer.id}); closePlayerModal();}
function banPlayer(){if(!selectedPlayer) return; sendNUIMessage('banPlayer',{id:selectedPlayer.id}); closePlayerModal();}
function warnPlayer(){if(!selectedPlayer) return; sendNUIMessage('warnPlayer',{id:selectedPlayer.id}); closePlayerModal();}
function teleportToPlayer(){if(!selectedPlayer) return; sendNUIMessage('teleportToPlayer',{id:selectedPlayer.id}); closePlayerModal();}
function bringPlayer(){if(!selectedPlayer) return; sendNUIMessage('bringPlayer',{id:selectedPlayer.id}); closePlayerModal();}
function freezePlayer(){if(!selectedPlayer) return; sendNUIMessage('freezePlayer',{id:selectedPlayer.id}); closePlayerModal();}
function spectatePlayer(){if(!selectedPlayer) return; sendNUIMessage('spectatePlayer',{id:selectedPlayer.id}); closePlayerModal();}
function healPlayer(){if(!selectedPlayer) return; sendNUIMessage('healPlayer',{id:selectedPlayer.id}); closePlayerModal();}
function revivePlayer(){if(!selectedPlayer) return; sendNUIMessage('revivePlayer',{id:selectedPlayer.id}); closePlayerModal();}
function showKickModal(){kickPlayer();}
function showBanModal(){banPlayer();}
function showWarnModal(){warnPlayer();}

// ========================================
// VEHICLE MANAGEMENT
// ========================================
function initializeVehicleGrid(category){
    const vehicles={
        police:[{name:'Police Cruiser',model:'police',icon:'fa-car-side'},{name:'Police SUV',model:'police2',icon:'fa-truck'},{name:'Police Bike',model:'policeb',icon:'fa-motorcycle'}],
        emergency:[{name:'Ambulance',model:'ambulance',icon:'fa-ambulance'},{name:'Fire Truck',model:'firetruk',icon:'fa-fire-extinguisher'}],
        civilian:[{name:'Adder',model:'adder',icon:'fa-car-side'},{name:'T20',model:'t20',icon:'fa-car-side'}]
    };
    const grid=document.getElementById('vehicle-grid'); if(!grid) return; grid.innerHTML='';
    vehicles[category].forEach(v=>{
        const item=document.createElement('div');
        item.className='vehicle-item';
        item.onclick=()=>spawnVehicle(v.model);
        item.innerHTML=`<i class="fas ${v.icon}"></i><p>${v.name}</p>`;
        grid.appendChild(item);
    });
}

function spawnVehicle(model){sendNUIMessage('spawnVehicle',{model});}
function deleteVehicle(){sendNUIMessage('deleteVehicle',{});}
function repairVehicle(){sendNUIMessage('repairVehicle',{});}
function refuelVehicle(){sendNUIMessage('refuelVehicle',{});}
function switchCategory(btn){
    const parent=btn.parentElement;
    parent.querySelectorAll('.category-btn').forEach(b=>b.classList.remove('active'));
    btn.classList.add('active');
    if(parent.classList.contains('vehicle-categories')) initializeVehicleGrid(btn.dataset.category);
    else if(parent.classList.contains('weapon-categories')) initializeWeaponGrid(btn.dataset.category);
}

// ========================================
// WEAPON MANAGEMENT
// ========================================
function initializeWeaponGrid(category){
    const weapons={
        pistols:[{name:'Pistol',hash:'WEAPON_PISTOL',icon:'fa-gun'}],
        rifles:[{name:'Assault Rifle',hash:'WEAPON_ASSAULTRIFLE',icon:'fa-gun'}],
        smg:[{name:'Micro SMG',hash:'WEAPON_MICROSMG',icon:'fa-gun'}]
    };
    const grid=document.getElementById('weapon-grid'); if(!grid) return; grid.innerHTML='';
    weapons[category].forEach(w=>{
        const item=document.createElement('div');
        item.className='weapon-item';
        item.onclick=()=>giveWeapon(w.hash);
        item.innerHTML=`<i class="fas ${w.icon}"></i><p>${w.name}</p>`;
        grid.appendChild(item);
    });
}

function giveWeapon(weapon){sendNUIMessage('giveWeapon',{weapon});}
function removeAllWeapons(){if(confirm('Alle Waffen entfernen?')) sendNUIMessage('removeAllWeapons',{});}

// ========================================
// MONEY MANAGEMENT
// ========================================
function giveMoney(){ /* ... wie vorher ... */ }
function removeMoney(){ /* ... wie vorher ... */ }

// ========================================
// SERVER TOOLS
// ========================================
function initializeWeatherGrid(){ /* ... wie vorher ... */ }
function changeWeather(weather){ /* ... wie vorher ... */ }
function changeTime(){ /* ... wie vorher ... */ }
function sendAnnouncement(){ /* ... wie vorher ... */ }
function cleanArea(){sendNUIMessage('cleanArea',{radius:100});}
function toggleNoclip(){sendNUIMessage('toggleNoclip',{});}
function reviveAll(){if(confirm('Alle Spieler wiederbeleben?')) sendNUIMessage('reviveAll',{});}
function fixVehicle(){sendNUIMessage('repairVehicle',{});}

// ========================================
// SETTINGS
// ========================================
function switchTheme(theme){currentTheme=theme;document.documentElement.setAttribute('data-theme',theme);document.querySelectorAll('.theme-btn').forEach(btn=>btn.classList.toggle('active',btn.dataset.theme===theme));}
function saveSettings(){sendNUIMessage('saveSettings',{keybind:document.getElementById('keybind-select').value,theme:currentTheme});showNotification('Einstellungen gespeichert','success');}

// ========================================
// UTILITIES
// ========================================
function sendNUIMessage(action,data){
    fetch(`https://${GetParentResourceName()}/${action}`,{
        method:'POST',
        headers:{'Content-Type':'application/json'},
        body: JSON.stringify(data)
    });
}
function showNotification(message,type='info'){
    const container=document.getElementById('notification-container');
    if(!container) return;
    const notif=document.createElement('div');
    notif.className=`notification ${type}`;
    notif.textContent=message;
    container.appendChild(notif);
    setTimeout(()=>{
        notif.style.animation='slideOut 0.3s';
        setTimeout(()=>notif.remove(),300);
    },3000);
}
function GetParentResourceName(){const queryString=window.location.search;return new URLSearchParams(queryString).get('resourceName')||'adminpanel_v2';}

// ========================================
// CLOCK UPDATE
// ========================================
setInterval(()=>{
    const now=new Date();
    const time=now.toLocaleTimeString('de-DE',{hour:'2-digit',minute:'2-digit'});
    const timeDisplay=document.getElementById('server-time');
    if(timeDisplay) timeDisplay.textContent=time;
},1000);
