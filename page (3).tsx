const plans = [
  {name:"Basis",price:"0 €",period:"dauerhaft kostenlos",description:"Für alle, die ihre Nachbarschaft entdecken möchten.",features:["Private Hausgemeinschaft","Öffentliche Nachbarschaft","Beiträge, Kommentare und Reaktionen","Basis-Chat und Veranstaltungen","Marktplatz und Nachbarschaftshilfe","5 KI-Anfragen pro Monat"],cta:"Kostenlos starten",featured:false},
  {name:"Premium",price:"4,99 €",period:"pro Monat · Konzeptpreis",description:"Mehr Möglichkeiten für aktive Bewohner.",features:["Alle Basis-Funktionen","Erweiterte KI-Funktionen","Erweiterte Suche","Unbegrenzte Sammlungen","Erweiterte Veranstaltungsorganisation","Persönliche Aktivitätsübersichten","Mehr Speicherplatz"],cta:"Premium vormerken",featured:true},
  {name:"Verwaltung",price:"29,90 €",period:"pro Monat ab · Konzeptpreis",description:"Organisation und Kommunikation für Hausverwaltungen.",features:["Verwaltungsdashboard","Mehrere Immobilien verwalten","Bewohner- und Rollenverwaltung","Schadensmanagement","Offizielle Mitteilungen","Erweiterte Auswertungen"],cta:"Verwaltung kontaktieren",featured:false}
];
export default function PricingPage(){
  return <main style={{maxWidth:1100,margin:"48px auto",padding:"0 20px",color:"#183348"}}>
    <a href="/" style={{color:"#258b7d"}}>← Hauskreis 24</a>
    <h1 style={{fontSize:38,marginBottom:8}}>Das passende Zuhause für deine Community.</h1>
    <p style={{color:"#647782",marginBottom:30}}>Starte kostenlos. Erweitere jederzeit, wenn du mehr möchtest.</p>
    <div style={{display:"grid",gridTemplateColumns:"repeat(auto-fit,minmax(250px,1fr))",gap:18}}>
      {plans.map(p=><section key={p.name} style={{background:"#fff",border:p.featured?"2px solid #258b7d":"1px solid #e3e9ec",borderRadius:18,padding:24,boxShadow:p.featured?"0 10px 35px #18334814":"none"}}>
        {p.featured&&<div style={{color:"#258b7d",fontWeight:800,fontSize:12,marginBottom:12}}>BELIEBTE WAHL</div>}
        <h2 style={{margin:"0 0 8px"}}>{p.name}</h2><div style={{fontSize:32,fontWeight:800}}>{p.price}</div>
        <div style={{fontSize:12,color:"#71818a",marginBottom:16}}>{p.period}</div>
        <p style={{color:"#647782",minHeight:45}}>{p.description}</p>
        <ul style={{paddingLeft:20,lineHeight:2}}>{p.features.map(f=><li key={f}>{f}</li>)}</ul>
        <a href="mailto:hallo@hauskreis-24.de?subject=Interesse%20an%20Hauskreis%2024" style={{display:"block",textAlign:"center",padding:12,borderRadius:10,background:p.featured?"#258b7d":"#edf2f4",color:p.featured?"white":"#183348",fontWeight:700}}>{p.cta}</a>
      </section>)}
    </div>
    <p style={{fontSize:12,color:"#71818a",marginTop:24}}>Preise sind unverbindliche Konzeptpreise. Abonnements und Zahlungen sind in diesem Starter noch nicht aktiviert. Vor Verkaufsstart werden Preisangaben, Steuern, Widerruf, Laufzeit und Kündigungsprozess rechtlich geprüft.</p>
  </main>
}
