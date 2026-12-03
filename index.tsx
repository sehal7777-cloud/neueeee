import { ScrollView, Text, View, StyleSheet } from "react-native";

const items = [
  ["🏠","Mein Haus","Neuigkeiten aus deiner Hausgemeinschaft"],
  ["📍","Nachbarschaft","Entdecke deine Umgebung"],
  ["💬","Nachrichten","Chat mit deinen Nachbarn"],
  ["📅","Veranstaltungen","Gemeinsame Aktivitäten"],
  ["🛍️","Marktplatz","Teilen, tauschen und verschenken"],
  ["✨","Hauskreis KI","Dein digitaler Assistent"]
];

export default function Home() {
  return <ScrollView style={s.page} contentContainerStyle={s.content}>
    <Text style={s.brand}>Hauskreis <Text style={s.accent}>24</Text></Text>
    <View style={s.hero}><Text style={s.title}>Gemeinsam zuhause.</Text><Text style={s.subtitle}>Deine Gemeinschaft. Alles an einem Ort.</Text></View>
    {items.map(([emoji,title,desc])=><View key={title} style={s.card}><Text style={s.cardTitle}>{emoji}  {title}</Text><Text style={s.desc}>{desc}</Text></View>)}
    <Text style={s.foot}>Hauskreis 24 · Entwicklungsstart 0.1.0</Text>
  </ScrollView>;
}
const s=StyleSheet.create({
  page:{flex:1,backgroundColor:"#f5f7f8"},content:{padding:20,gap:14},
  brand:{fontSize:24,fontWeight:"800",color:"#183348",marginTop:18},
  accent:{color:"#258b7d"},hero:{backgroundColor:"#183348",padding:24,borderRadius:20,marginVertical:10},
  title:{fontSize:28,fontWeight:"800",color:"#fff"},subtitle:{fontSize:14,color:"#d1e0e8",marginTop:8},
  card:{backgroundColor:"#fff",borderRadius:15,padding:18,borderWidth:1,borderColor:"#e6ebee"},
  cardTitle:{fontSize:17,fontWeight:"700",color:"#183348"},desc:{fontSize:14,color:"#647782",marginTop:7},
  foot:{fontSize:12,color:"#71818a",marginVertical:16}
});
