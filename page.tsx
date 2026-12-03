const modules = [
  ["🏠","Mein Haus","Neuigkeiten und Informationen aus deiner privaten Hausgemeinschaft."],
  ["📍","Nachbarschaft","Entdecke öffentliche Gruppen und Aktivitäten in deiner Umgebung."],
  ["💬","Nachrichten","Kommuniziere direkt mit Nachbarn und Gruppen."],
  ["📅","Veranstaltungen","Organisiere Treffen, Hausfeste und gemeinsame Aktivitäten."],
  ["🛍️","Marktplatz","Verschenken, tauschen und Dinge in der Nachbarschaft teilen."],
  ["🤝","Nachbarschaftshilfe","Finde Unterstützung oder biete deine Hilfe an."],
  ["🔧","Schadensmeldungen","Melde Probleme an deine Hausverwaltung."],
  ["✨","Hauskreis KI","Ein intelligenter Assistent für deine Gemeinschaft."]
];
export default function Home() {
  return <main className="shell">
    <header className="top"><div className="brand">Hauskreis <span>24</span></div><nav style={{display:"flex",gap:16,alignItems:"center"}}><a href="/pricing">Preise</a><a href="/premium">Premium</a><div className="pill">Gemeinsam zuhause</div></nav></header>
    <section className="hero"><h1>Deine Gemeinschaft.<br/>Alles an einem Ort.</h1><p>Verbinde dich mit deinem Haus und deiner Nachbarschaft.</p></section>
    <section className="grid">{modules.map(([icon,title,desc])=><article className="card" key={title}><h2>{icon} &nbsp;{title}</h2><p>{desc}</p></article>)}</section>
    <p className="note">Technischer Starter – Demo-Oberfläche. Anmeldung und Datenfunktionen werden nach Supabase-Konfiguration aktiviert.</p>
  </main>;
}
