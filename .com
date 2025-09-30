// HBC - Single-file React + Tailwind prototype
// Save this as pages/index.jsx in a Next.js + Tailwind project.
// Instructions:
// 1) Create a Next.js project: npx create-next-app@latest hbc-site and choose app/router as you prefer.
// 2) Install TailwindCSS following the Next.js guide (https://tailwindcss.com/docs/guides/nextjs).
// 3) Replace pages/index.jsx (or app/page.jsx) with this file's contents.
// 4) Run npm run dev and open http://localhost:3000

import { useState } from 'react';

const INVENTORY = [
  { id:1, make:'Toyota', model:'Corolla', year:2016, price_Q:67000, img:null },
  { id:2, make:'Toyota', model:'Hilux', year:2018, price_Q:270000, img:null },
  { id:3, make:'Honda', model:'Civic', year:2015, price_Q:49000, img:null },
  { id:4, make:'Nissan', model:'Sentra', year:2019, price_Q:61900, img:null },
  { id:5, make:'Hyundai', model:'Tucson', year:2017, price_Q:79000, img:null },
  { id:6, make:'Toyota', model:'RAV4', year:2017, price_Q:120000, img:null },
  { id:7, make:'Ford', model:'Ranger', year:2017, price_Q:167000, img:null },
  { id:8, make:'Chevrolet', model:'Spark', year:2012, price_Q:37500, img:null },
  { id:9, make:'Kia', model:'Sportage', year:2014, price_Q:65000, img:null },
  { id:10, make:'Mazda', model:'Mazda3', year:2017, price_Q:74900, img:null },
  { id:11, make:'Chevrolet', model:'Sonic', year:2015, price_Q:48000, img:null },
  { id:12, make:'Toyota', model:'Land Cruiser Prado', year:2019, price_Q:465000, img:null },
  { id:13, make:'Nissan', model:'X-Trail', year:2016, price_Q:105000, img:null },
  { id:14, make:'Suzuki', model:'Celerio', year:2020, price_Q:62900, img:null },
  { id:15, make:'Volkswagen', model:'Jetta', year:2018, price_Q:86900, img:null },
  { id:16, make:'Nissan', model:'X-Trail', year:2021, price_Q:159900, img:null },
  { id:17, make:'Mazda', model:'CX-5', year:2021, price_Q:136990, img:null },
  { id:18, make:'Toyota', model:'Corolla IM', year:2017, price_Q:68000, img:null },
  { id:19, make:'Ford', model:'Ranger', year:2022, price_Q:239000, img:null },
  { id:20, make:'Volkswagen', model:'Jetta', year:2019, price_Q:104900, img:null },
  { id:21, make:'Hyundai', model:'Grand i10', year:2018, price_Q:42000, img:null },
  { id:22, make:'Kia', model:'Rio', year:2020, price_Q:63000, img:null },
];

export default function HomePage(){
  const [query, setQuery] = useState('');
  const [filterMake, setFilterMake] = useState('All');
  const [selected, setSelected] = useState(null);
  const [testDrive, setTestDrive] = useState({open:false, car:null});
  const makes = ['All', ...Array.from(new Set(INVENTORY.map(v=>v.make)))];

  const filtered = INVENTORY.filter(v=>{
    if(filterMake !== 'All' && v.make !== filterMake) return false;
    const q = query.trim().toLowerCase();
    if(!q) return true;
    return (${v.make} ${v.model} ${v.year} ${v.price_Q}).toLowerCase().includes(q);
  });

  function openTestDrive(car){
    setTestDrive({open:true, car});
  }

  function submitTestDrive(e){
    e.preventDefault();
    const form = new FormData(e.target);
    const payload = Object.fromEntries(form.entries());
    // TODO: call backend API to save the lead. For now we log to console and show a thank you.
    console.log('Test drive request:', payload);
    alert('Solicitud enviada. Nos comunicaremos contigo pronto.');
    setTestDrive({open:false, car:null});
  }

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Topbar */}
      <header className="bg-white shadow">
        <div className="max-w-7xl mx-auto px-4 py-4 flex items-center justify-between">
          <div className="flex items-center gap-4">
            <div className="text-2xl font-bold text-indigo-600">HBC</div>
            <div className="text-sm text-gray-600">Car Dealership - Catálogo de Autos</div>
          </div>
          <div className="flex items-center gap-3">
            <a href="https://wa.me/50212345678" target="_blank" rel="noreferrer" className="px-3 py-2 bg-green-500 text-white rounded-md">WhatsApp</a>
            <a href="#contact" className="px-3 py-2 bg-indigo-600 text-white rounded-md">Contact</a>
          </div>
        </div>
      </header>

      {/* Hero / Search */}
      <main className="max-w-7xl mx-auto p-4">
        <section className="bg-white rounded-lg shadow p-6 mb-6">
          <h1 className="text-2xl font-semibold mb-2">Encuentra tu próximo vehículo</h1>
          <p className="text-sm text-gray-500 mb-4">Catálogo en Quetzales (Q). Filtra por marca, busca por modelo o año.</p>

          <div className="flex gap-3 flex-wrap">
            <input value={query} onChange={e=>setQuery(e.target.value)} placeholder="Buscar marca, modelo, año o precio" className="flex-1 px-4 py-2 border rounded-md" />
            <select value={filterMake} onChange={e=>setFilterMake(e.target.value)} className="px-4 py-2 border rounded-md">
              {makes.map(m=> <option key={m} value={m}>{m}</option>)}
            </select>
          </div>
        </section>

        {/* Grid */}
        <section>
          <div className="grid gap-4 grid-cols-1 sm:grid-cols-2 lg:grid-cols-3">
            {filtered.map(car=> (
              <article key={car.id} className="bg-white rounded-lg shadow p-4 flex flex-col">
                <div className="h-40 bg-gray-100 rounded-md mb-4 flex items-center justify-center text-gray-400">Imagen - {car.make} {car.model}</div>
                <div className="flex-1">
                  <h3 className="font-semibold text-lg">{car.make} {car.model} <span className="text-sm text-gray-500">({car.year})</span></h3>
                  <p className="text-indigo-600 font-bold text-xl mt-2">Q {car.price_Q.toLocaleString('es-GT')}</p>
                  <p className="text-sm text-gray-500 mt-2">Kilometraje: -- | Transmisión: --</p>
                </div>
                <div className="mt-4 flex gap-2">
                  <button onClick={()=>setSelected(car)} className="flex-1 px-3 py-2 bg-gray-200 rounded-md">Ver detalles</button>
                  <button onClick={()=>openTestDrive(car)} className="px-3 py-2 bg-indigo-600 text-white rounded-md">Solicitar prueba</button>
                </div>
              </article>
            ))}
          </div>
        </section>

        {/* Footer / Social */}
        <footer id="contact" className="mt-10 bg-white rounded-lg shadow p-6">
          <div className="flex flex-col md:flex-row md:justify-between gap-6">
            <div>
              <h4 className="font-semibold">HBC</h4>
              <p className="text-sm text-gray-500">Dealer de autos. Síguenos en nuestras redes sociales.</p>
            </div>
            <div className="flex items-center gap-3">
              <a href="https://facebook.com" target="_blank" rel="noreferrer" className="px-3 py-2 border rounded-md">Facebook</a>
              <a href="https://instagram.com" target="_blank" rel="noreferrer" className="px-3 py-2 border rounded-md">Instagram</a>
              <a href="https://wa.me/50212345678" target="_blank" rel="noreferrer" className="px-3 py-2 border rounded-md">WhatsApp</a>
            </div>
          </div>
        </footer>
      </main>

      {/* Selected car modal */}
      {selected && (
        <div className="fixed inset-0 bg-black bg-opacity-40 flex items-center justify-center p-4">
          <div className="bg-white rounded-lg shadow max-w-2xl w-full p-6">
            <div className="flex justify-between items-start">
              <h3 className="text-xl font-semibold">{selected.make} {selected.model} ({selected.year})</h3>
              <button onClick={()=>setSelected(null)} className="text-gray-500">Cerrar</button>
            </div>
            <div className="mt-4 grid grid-cols-1 md:grid-cols-2 gap-4">
              <div className="h-56 bg-gray-100 rounded-md flex items-center justify-center">Galería / Imagen</div>
              <div>
                <p className="font-bold text-2xl text-indigo-600">Q {selected.price_Q.toLocaleString('es-GT')}</p>
                <ul className="mt-4 text-sm text-gray-600 space-y-2">
                  <li>Kilometraje: --</li>
                  <li>Combustible: --</li>
                  <li>Transmisión: --</li>
                  <li>Contacto: <a href="https://wa.me/50212345678" className="text-green-600">WhatsApp</a></li>
                </ul>
                <div className="mt-4 flex gap-2">
                  <button onClick={()=>openTestDrive(selected)} className="px-4 py-2 bg-indigo-600 text-white rounded-md">Solicitar prueba</button>
                  <a href={https://wa.me/50212345678?text=Estoy%20interesado%20en%20el%20${encodeURIComponent(selected.make+' '+selected.model)}} className="px-4 py-2 border rounded-md">Contactar por WhatsApp</a>
                </div>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Test Drive Modal */}
      {testDrive.open && (
        <div className="fixed inset-0 bg-black bg-opacity-40 flex items-center justify-center p-4">
          <div className="bg-white rounded-lg shadow max-w-lg w-full p-6">
            <h3 className="text-xl font-semibold">Solicitud de prueba de manejo</h3>
            <p className="text-sm text-gray-500">Vehículo: {testDrive.car.make} {testDrive.car.model} ({testDrive.car.year})</p>
            <form onSubmit={submitTestDrive} className="mt-4 space-y-3">
              <input type="hidden" name="carId" value={testDrive.car.id} />
              <div>
                <label className="block text-sm">Nombre</label>
                <input name="name" required className="w-full px-3 py-2 border rounded-md" />
              </div>
              <div>
                <label className="block text-sm">Teléfono / WhatsApp</label>
                <input name="phone" required className="w-full px-3 py-2 border rounded-md" />
              </div>
              <div>
                <label className="block text-sm">Fecha preferida</label>
                <input name="date" type="date" required className="w-full px-3 py-2 border rounded-md" />
              </div>
              <div className="flex gap-2 justify-end">
                <button type="button" onClick={()=>setTestDrive({open:false, car:null})} className="px-4 py-2 border rounded-md">Cancelar</button>
                <button type="submit" className="px-4 py-2 bg-indigo-600 text-white rounded-md">Enviar solicitud</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Tawk.to simple integration (replace with your widget id) */}
      <script dangerouslySetInnerHTML={{__html:`
        var Tawk_API=Tawk_API||{}, Tawk_LoadStart=new Date();
        (function(){
        var s1=document.createElement("script"),s0=document.getElementsByTagName("script")[0];
        s1.async=true;
        s1.src='https://embed.tawk.to/YOUR_TAWK_ID/default';
        s1.charset='UTF-8';
        s1.setAttribute('crossorigin','*');
        s0.parentNode.insertBefore(s1,s0);
        })();
      `}} />

    </div>
