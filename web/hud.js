const $ = (id) => document.getElementById(id);
const labels = ['battery', 'signal', 'altitude', 'distance', 'speed', 'mode', 'zoom', 'heading'];
let text = {};

const pad = (n) => String(n).padStart(2, '0');

const clock = () => {
    const d = new Date();
    return `${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`;
};

const batteryColor = (value) => {
    if (value <= 0.2) return '#ff3b3b';
    if (value <= 0.5) return '#f5c451';
    return '#3ddc84';
};

const setHud = (data) => {
    $('hud').classList.toggle('hidden', !data.show);
    if (!data.show) return;
    text = data.text;
    document.documentElement.dir = data.rtl ? 'rtl' : 'ltr';
    $('title').textContent = text.title;
    labels.forEach((key) => {
        $(`label-${key}`).textContent = text[key];
    });
};

const setSignal = (value) => {
    const active = Math.ceil(value * 4);
    document.querySelectorAll('#signal-bars i').forEach((bar, i) => bar.classList.toggle('on', i < active));
    $('noise').style.opacity = value < 0.3 ? String((0.3 - value) * 2.5) : '0';
};

const setWarning = (key) => {
    $('warning').classList.toggle('hidden', !key);
    if (key) $('warning').textContent = text[key];
};

const update = (data) => {
    const battery = Math.round(data.battery * 100);
    $('battery-value').textContent = `${battery}%`;
    $('battery-bar').style.width = `${battery}%`;
    $('battery-bar').style.background = batteryColor(data.battery);
    $('altitude').textContent = `${data.altitude.toFixed(1)} m`;
    $('distance').textContent = `${Math.round(data.distance)} m`;
    $('speed').textContent = `${Math.round(data.speed)} km/h`;
    $('heading').textContent = `${Math.round((360 - data.heading) % 360)}°`;
    $('zoom').textContent = `${data.zoom.toFixed(1)}x`;
    $('mode').textContent = text[data.mode] || data.mode;
    setSignal(data.signal);
    setWarning(data.warning);
};

const setRecording = (data) => {
    $('hud').classList.toggle('recording', data.active);
    $('rec-text').textContent = data.active ? 'REC' : 'LIVE';
};

const handlers = { hud: setHud, update, recording: setRecording };

window.addEventListener('message', (e) => {
    const handler = handlers[e.data.action];
    if (handler) handler(e.data);
});

setInterval(() => {
    $('clock').textContent = clock();
}, 1000);
