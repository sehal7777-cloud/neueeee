export default function PremiumPage(){
  return <main style={{maxWidth:850,margin:"48px auto",padding:"0 20px",color:"#183348"}}>
    <a href="/" style={{color:"#258b7d"}}>← Hauskreis 24</a>
    <section style={{background:"#183348",color:"white",padding:32,borderRadius:22,marginTop:24}}>
      <div style={{fontSize:12,fontWeight:800,color:"#9edbd0",letterSpacing:1}}>HAUSKREIS PREMIUM</div>
      <h1 style={{fontSize:36,margin:"12px 0"}}>Mehr aus deiner Gemeinschaft machen.</h1>
      <p style={{color:"#d1e0e8",lineHeight:1.6}}>Erweiterte Suche, intelligente KI-Funktionen und persönliche Werkzeuge – zusätzlich zu den kostenlosen Community-Funktionen.</p>
      <a href="/pricing" style={{display:"inline-block",background:"#55b7a7",color:"#102b3e",fontWeight:800,padding:"12px 18px",borderRadius:10,marginTop:12}}>Tarife ansehen</a>
    </section>
    <h2>Premium-Vorteile</h2>
    <div style={{display:"grid",gridTemplateColumns:"repeat(auto-fit,minmax(220px,1fr))",gap:14}}>
      {["Erweiterter KI-Assistent","Intelligente Suche","Unbegrenzte Sammlungen","Persönliche Aktivitätsübersicht","Erweiterte Veranstaltungsplanung","Mehr persönlicher Speicher"].map(x=><div key={x} style={{background:"white",border:"1px solid #e3e9ec",padding:18,borderRadius:14}}>✦ &nbsp;{x}</div>)}
    </div>
    <p style={{fontSize:12,color:"#71818a",marginTop:24}}>Premium-Status und Berechtigungen müssen vor der Freischaltung serverseitig anhand einer bestätigten Zahlung geprüft werden.</p>
  </main>
}
