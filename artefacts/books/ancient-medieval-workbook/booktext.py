import json,sys
src,out,which=sys.argv[1],sys.argv[2],sys.argv[3]
t=json.load(open(src))
if which=='ancient-medieval':
    E=dict(title="Ancient and Medieval India",sub="The workbook you fill in. Six chapters for Prelims and GS I, from the Stone Age to the Mughals and the Marathas, with art and culture inside the history.",
      how=["This is not a book to read. It's a book to finish.","Ancient and medieval history is learnt by putting rulers, texts and monuments in the right place and the right order. Here you fill the gaps, label schematic maps and temple plans, build timelines, sort, recall, explain why, and write one Mains answer in every chapter. Use it next to whatever history book you already trust; every chapter starts with \"read your main book first\"."],
      colour=["Dates and dynasties","Rulers, saints and writers","Texts, monuments and art","Things I keep getting wrong"],htmlTitle="Ancient and Medieval India Workbook",footer="Aspiran · Ancient and Medieval India Workbook (draft)")
    H=dict(title="प्राचीन और मध्यकालीन भारत",sub="वह वर्कबुक जिसे आप भरते हैं। Prelims और GS I के छह अध्याय, पाषाण युग से मुग़लों और मराठों तक, इतिहास के भीतर कला और संस्कृति के साथ।",
      how=["यह पढ़ने की किताब नहीं, पूरी करने की किताब है।","प्राचीन और मध्यकालीन इतिहास शासकों, ग्रंथों और स्मारकों को सही जगह और सही क्रम में रखकर सीखा जाता है। यहाँ आप ख़ाली जगहें भरते हैं, सांकेतिक नक्शों और मंदिर योजनाओं पर लेबल लगाते हैं, समयरेखाएँ बनाते हैं, छाँटते हैं, याद करते हैं, 'क्योंकि' लिखते हैं, और हर अध्याय में एक Mains उत्तर लिखते हैं। इसे अपनी भरोसेमंद इतिहास की किताब के साथ इस्तेमाल कीजिए; हर अध्याय \"पहले अपनी मुख्य किताब पढ़िए\" से शुरू होता है।"],
      colour=["तारीख़ें और वंश","शासक, संत और लेखक","ग्रंथ, स्मारक और कला","जिनमें मैं बार-बार ग़लती करता/करती हूँ"],htmlTitle="प्राचीन और मध्यकालीन भारत वर्कबुक",footer="Aspiran · प्राचीन और मध्यकालीन भारत वर्कबुक (प्रारूप)")
else:
    E=dict(title="International Relations",sub="The workbook you fill in. Six chapters for GS II: India's foreign policy, its neighbours, groupings, global institutions, the major powers and the diaspora.",
      how=["This is not a book to read. It's a book to finish.","International relations is learnt by linking each relationship to India's interests and keeping the facts up to date. Here you fill the gaps, build tables and diagrams, sort, recall, explain why, write one Mains answer in every chapter, and keep a news log that grows until the exam. Use it next to your main IR source and a monthly current-affairs issue; every chapter starts with \"read your main source first\"."],
      colour=["Dates, treaties and summits","Countries and groupings","Institutions and agreements","Things I keep getting wrong"],htmlTitle="International Relations Workbook",footer="Aspiran · International Relations Workbook (draft)")
    H=dict(title="अंतरराष्ट्रीय संबंध",sub="वह वर्कबुक जिसे आप भरते हैं। GS II के छह अध्याय: भारत की विदेश नीति, पड़ोसी, समूह, वैश्विक संस्थाएँ, बड़ी शक्तियाँ और प्रवासी भारतीय।",
      how=["यह पढ़ने की किताब नहीं, पूरी करने की किताब है।","अंतरराष्ट्रीय संबंध हर रिश्ते को भारत के हितों से जोड़कर और तथ्यों को ताज़ा रखकर सीखे जाते हैं। यहाँ आप ख़ाली जगहें भरते हैं, तालिकाएँ और चित्र बनाते हैं, छाँटते हैं, याद करते हैं, 'क्योंकि' लिखते हैं, हर अध्याय में एक Mains उत्तर लिखते हैं, और एक समाचार लॉग रखते हैं जो परीक्षा तक बढ़ता है। इसे अपने मुख्य IR स्रोत और मासिक करेंट अफ़ेयर्स के साथ इस्तेमाल कीजिए; हर अध्याय \"पहले अपना मुख्य स्रोत पढ़िए\" से शुरू होता है।"],
      colour=["तारीख़ें, संधियाँ और शिखर सम्मेलन","देश और समूह","संस्थाएँ और समझौते","जिनमें मैं बार-बार ग़लती करता/करती हूँ"],htmlTitle="अंतरराष्ट्रीय संबंध वर्कबुक",footer="Aspiran · अंतरराष्ट्रीय संबंध वर्कबुक (प्रारूप)")
t['en'].update(E); t['hi'].update(H)
s=json.dumps(t,ensure_ascii=False,indent=1)
for w in ['हेतु','एवं','अतः','कृपया','द्वारा','तथा','प्रारंभ']: assert w not in s,(w)
open(out,'w').write(s)
