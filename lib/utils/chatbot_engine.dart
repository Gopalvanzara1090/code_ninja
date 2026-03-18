import '../models/chat_response.dart';
import 'dart:math';

class ChatbotEngine {
  final Random _random = Random();

  // --- Intent keyword lists ---
  static const _crisisKeywords = [
    'suicide', 'suicidal', 'marna chahta', 'marna chahti', 'marna chahata',
    'khatam karna', 'zindagi khatam', 'jeena nahi chahta', 'jeena nahi chahti',
    'nahi rehna', 'mar jaana', 'khud ko hurt', 'self harm', 'cut myself',
    'end my life', 'kill myself', 'mar jana chahta', 'nahi jeena',
  ];

  static const _examStressKeywords = [
    'jee', 'neet', 'board exam', 'boards', 'cbse', 'icse', 'gate', 'upsc',
    'marks', 'fail', 'fail ho gaya', 'fail ho gayi', 'paper', 'syllabus',
    'rank', 'percentile', 'topper', 'padhna', 'padhai', 'exam ka pressure',
    'exam stress', 'exam tension', 'exam ke liye', 'exam mein', 'exam fail',
    'result', 'score', 'aggregate', 'grade', 'gpa', 'semester', 'attendance',
  ];

  static const _careerKeywords = [
    'placement', 'job', 'interview', 'package', 'internship', 'offer letter',
    'career', 'company', 'campus', 'salary', 'lpa', 'ctc', 'resume', 'cv',
    'coding round', 'aptitude', 'hr round', 'selection', 'rejected', 'rejection',
    'startup', 'mnc', 'it job', 'engineering job', 'unemployed', 'jobless',
  ];

  static const _familyPressureKeywords = [
    'parents', 'papa', 'mummy', 'mom', 'dad', 'ghar wale', 'gharwale',
    'sharma ji', 'relatives', 'comparison', 'compare kar rahe', 'expectations',
    'bade ho jao', 'shadi', 'family pressure', 'log kya kahenge',
    'padhai nahi ki', 'disappointing', 'proud nahi', 'naraaz',
  ];

  static const _isolationKeywords = [
    'akela', 'akeli', 'lonely', 'loneliness', 'hostel', 'dost nahi',
    'friends nahi', 'no friends', 'koi nahi', 'isolated', 'isolation',
    'homesick', 'ghar yaad', 'naya shahar', 'nahi bata sakta',
    'kisi se baat nahi', 'samajhta nahi', 'samajhti nahi',
  ];

  static const _academicFailureKeywords = [
    'backlog', 'arrear', 're-exam', 'detained', 'fail hua', 'fail hui',
    'drop', 'year drop', 'gap year', 'college se nikal', 'rusticated',
    'low cgpa', 'back paper', 'supplementary',
  ];

  static const _depressionKeywords = [
    'udaas', 'bahut udaas', 'rona', 'ro raha', 'ro rahi', 'crying',
    'hopeless', 'worthless', 'meaningless', 'zaroorat nahi', 'kuch nahi hoga',
    'nahi ho sakta', 'depressed', 'depression', 'anhedonia', 'feel nothing',
    'numb', 'khaana nahi khaya', 'neend nahi', 'uthna nahi chahta',
  ];

  static const _anxietyKeywords = [
    'anxiety', 'anxious', 'panic', 'panic attack', 'ghabra', 'ghabrahat',
    'nervous', 'nervousness', 'overthink', 'overthinking', 'tension',
    'tension mein', 'dar', 'dara hua', 'heart racing', 'dar lag raha',
    'worry', 'worried', 'chinta', 'chinta ho rahi',
  ];

  static const _greetingKeywords = [
    'hi', 'hello', 'hey', 'hii', 'helo', 'namaste', 'namaskar',
    'sat sri akal', 'jai shree ram', 'good morning', 'good evening',
    'kya haal hai', 'kaise ho', 'sab theek', 'how are you',
  ];

  static const _motivationKeywords = [
    'motivate', 'motivation', 'inspire', 'inspiration', 'quote',
    'feel better', 'better feel', 'help me', 'kuch sunao', 'achha lagao',
    'himmat', 'hosla', 'strength', 'positive', 'positivity',
  ];

  // --- Response pools ---
  static const _greetingResponses = [
    "Namaste! 🙏 Main MindBot hoon — aapka dost, aapka saathi. Aaj kaisa feel ho raha hai? Khulke batao, yahan sab safe hai.",
    "Hello yaar! 😊 MindBot here. Aaj kuch share karna chahte ho? Padhai, ghar, ya kuch bhi — main sun raha hoon.",
    "Hey! Kaise ho? 🌸 Yaar, aaj ka din kaisa raha? Kuch tension hai toh batao, akele mat raho.",
    "Jai ho! 🙏 Aapka swagat hai. Main samjhaunga, judge nahi karunga. Bolo, kya chal raha hai life mein?",
  ];

  static const _examStressResponses = [
    "Yaar, exam ka pressure toh sach mein bahut heavy hota hai. 😔 Par sun — ek exam se tumhari puri zindagi define nahi hoti. JEE/NEET fail karne wale bhi aaj IAS, entrepreneurs, doctors hain. Ek step at a time lo. Aaj kya plan hai padhai ka?",
    "Board/entrance exam stress bahut real hai bhai. 📚 Magar research kehta hai — jo students short breaks lete hain, woh zyada yaad rakhte hain! Pomodoro try karo: 25 min padho, 5 min break lo. Aur neend mat chodo — brain consolidation raat ko hi hoti hai. Kaunsa subject sabse tough lag raha hai abhi?",
    "Marks se zyada aap matter karte ho. 💙 Topper banana ek goal hai, par khush rehna bhi zaroori hai. Ek kaam karo — aaj notes likhte waqt ek cup chai banao, achhi jagah baitho. Stress mein padhai kam absorb hoti hai. Relax karo pehle.",
    "JEE/NEET ka safar bahut long hai yaar. 🔥 Aaj agar ek topic samajh aaya toh woh bhi jeet hai. Itna bada mat socho — bas aaj ka kaam karo. Kal dekhenge kal. Tumhare teachers ya senior se ek baar baat karo, strategy clear karenge.",
  ];

  static const _careerResponses = [
    "Placements ka pressure real hai yaar. 😤 Par suno — package sirf ek number hai. Culture, growth, learning — yeh sab zyada matter karta hai long term mein. Ek company ne reject kiya, toh story khatam nahi hui. Agle round ki prep karo. Kaunsi company ke liye prepare kar rahe ho?",
    "Interview rejection bahut dard deta hai. 💔 Par Sundar Pichai ko Google ne bhi reject kiya tha pehle! Seriously. Rejection ek lesson hai, not a verdict. Feedback lo, improve karo. Tum kaafi capable ho — ek 'no' se prove nahi hota ulta. Kya hua interview mein?",
    "Internship / job aane mein time lagta hai bhai. ⏳ Resume strong banana zaroori hai — projects, GitHub, certifications. LinkedIn active karo. Referrals se 70% jobs milti hain. Apne seniors se connect karo. Skills mein investment career ki best investment hai.",
    "Career anxiety common hai IIT/NIT/college mein. 🎓 Par yaad raho — 22-23 saal mein zindagi decide nahi hoti. Bahut log 25-30 ke baad pivot karte hain aur successful hote hain. Aaj ki best cheez: ek skill seekho jo tumhe genuinely pasand ho.",
  ];

  static const _familyPressureResponses = [
    "Ghar waalon ka pressure sach mein bahut frustrating hota hai. 😞 Woh pyaar mein aise karte hain — par kabhi kabhi samajh nahi aata. Ek kaam karo: unhe ek din apni feelings calmly batao — na argument mein, na gusse mein. 'Main try kar raha hoon, pressure se mushkil hoti hai mujhe' — itna kaafi hai kabhi kabhi.",
    "Sharma ji ki comparison? Bhai, unke ghar ka drama kuch alag hoga! 😄 Seriously though — har family ka pressure alag hota hai. Tum apni journey mein ho. Comparison best thief of joy hai. Apne strengths list karo aaj — sirf teen. Dekhte hain tum kya ho independently.",
    "Parents ki expectations aur apni reality — yeh gap bahut painful hota hai. 💙 Tumhe har cheez mein unhe convince nahi karna. Apna best karo aur usse clearly communicate karo. Joint families mein pressure zyada hota hai — par tum apna mental health pehle rakho.",
    "Log kya kahenge? Yaar, woh log tumhari EMI nahi bharenge, tumhara exam nahi denge. 🔥 Apni life apne liye jiyo. Family se love hai, par boundaries bhi zaroori hain. Aaj ka affirmation: 'Main apni mehnat pe focus karunga, na doosron ki opinions pe.'",
  ];

  static const _isolationResponses = [
    "Hostel ya naye shahar mein akela feel karna bahut normal hai bhai. 🏠 Pehle months sabse tough hote hain. Ek kaam karo: apni classe mein ya hostel mein ek insaan ko 'chai peeyoge?' poochho. Connection ek step se shuru hota hai. Tum alone nahi ho is feeling mein.",
    "Ghar ki yaad aana — yeh weakness nahi hai. 💙 Bohot brave kaam kiya hai tum ne ghar chhodke padhne aaya ho. WhatsApp pe family se zyada baat karo. Aur ek club ya society join karo college mein — interest-based connection sabse real hota hai.",
    "Koi samajhta nahi feel hota hai — yeh bahut isolating hota hai. 😔 Par main yahan hoon sunne ko. Tum jo feel kar rahe ho, woh valid hai. Ek therapist ya counselor se baat karne ka option consider karo — college mein usually free hoti hai yeh service.",
    "Dost banana easy nahi hota, especially introvert ho toh. 🌸 Par remember — quality over quantity. Ek sach ka dost kaafi hai. Online communities bhi real hoti hain — subreddits, Discord servers, same-interest groups. Tum worthy of connection ho.",
  ];

  static const _academicFailureResponses = [
    "Backlog ya arrear — sun, yeh zindagi ka ant nahi hai. 📚 Bahut engineers, doctors aaj success mein hain jo multiple attempts liye. Ek subject ek baar clear karo — sab ek saath mat socho. College counselor se baat karo plan banane ke liye. Tum capable ho.",
    "Fail hone ka dard real hai. 😔 Par statistics dekhte hain — IIT ke bhi 30% students backlogs lete hain. Tum akele nahi ho. Yeh ek setback hai, end game nahi. Agle attempt ke liye kya strategy hogi — aao plan banate hain saath mein.",
    "Year drop ya gap year — society jo bhi kahe, yeh sometimes best decision hota hai. 🔥 Neeraj Chopra ne extra year liya training ke liye. Outcome matters, not timeline. Apni preparation mein focus karo, doosron ke timeline pe nahi.",
  ];

  static const _depressionResponses = [
    "Jo feel ho raha hai woh real hai, aur tum akele nahi ho. 💙 Depression ek medical condition hai — weakness nahi. Aaj ek kaam karo: 10 min bahar jao, thoda dhoop lo. Vitamin D aur movement genuinely help karte hain. Aur please ek trusted insaan se baat karo aaj.",
    "Udaas rehna, kuch achha nahi lagta — yeh signs hain ki tumhe support chahiye. 🌸 College mein usually free counseling hoti hai. iCall (9152987821) pe baat karo — Hindi mein baat kar sakte ho. Aaj ka ek chhota step: brush karo, paani piyo, ek insaan ko message karo.",
    "Rona OK hai. Sach mein. 💙 Emotions release hote hain toh. Par agar yeh feeling roz wali ho gayi hai, toh professional help genuinely change karti hai. NIMHANS helpline: 080-46110007. Tum deserve karte ho better feel karna.",
    "Khud ko hurt karne ke baare mein socha hai? Agar aisa kuch hai — please iCall pe call karo abhi: 9152987821. Yeh sabse brave kaam hoga. Main tumse care karta hoon. 🙏",
  ];

  static const _anxietyResponses = [
    "Anxiety aur panic bahut scary feel hote hain. Abhi ek kaam karo: 4-7-8 breathing. 4 sec inhale... 7 sec hold... 8 sec exhale. Yeh vagus nerve ko calm karta hai — science proven! Repeat karein 3 baar. Better feel hua? 🫁",
    "Overthinking ka loop toot-ta nahi lagta — main samajhta hoon. 💙 Ek technique hai: 5-4-3-2-1 grounding. 5 cheezein dekho, 4 chhuo, 3 sunno, 2 smell karo, 1 taste karo. Yeh brain ko present moment mein laata hai anxiety se nikaalta hai.",
    "Exam/career anxiety mein body fight-or-flight mein chali jaati hai. 😤 Cortisol badh jaata hai. Cold water pe piye, 20 jumping jacks karo — body ko signal do ki physical danger nahi hai. Fir likhne baitho — jo worry hai, paper pe nikaalo. 'Brain dump' anxiety kam karta hai.",
    "Ghabrahat normal hai aisi situations mein. 🌸 Par agar yeh daily ho rahi hai, khaana-neend affect ho rahi hai, toh ek mental health professional se zaroor milna chahiye. iCall: 9152987821. Woh Hindi mein help karte hain.",
  ];

  static const _motivationResponses = [
    "APJ Abdul Kalam ne kaha tha: 'सपने वो नहीं जो नींद में आते हैं, सपने वो हैं जो नींद उड़ा देते हैं।' 🔥 Tum ek dream ke liye lad rahe ho. Karta raho.",
    "Vivekananda ji: 'उठो, जागो और तब तक मत रुको जब तक लक्ष्य प्राप्त न हो जाए।' 💙 Chhoti haar aage ki jeet ka hissa hai.",
    "Har toofan ek din rukta hai. 🌸 Tum abhi us toofan mein ho — tab bhi khade ho, yeh in itself bravery hai. Better days aate hain, promise.",
    "Tum kaafi ho. Aaj ke liye, is waqt ke liye. 💪 Aaj sirf ek kaam karo jo tumhe thoda better feel karae — exercise, music, call a friend. Ek kadam kaafi hai.",
    "'यह भी बीत जाएगा।' — Yeh Indian wisdom ka sabse powerful sentence hai. 🙏 Har phase temporary hai. Tum stronger ban rahe ho har roz.",
  ];

  static const _generalResponses = [
    "Haan yaar, bolo — main sun raha hoon. 😊 Kya chal raha hai life mein? Padhai, ghar, dost — kuch bhi share karo. Yahan safe jagah hai.",
    "Samajh raha hoon. 💙 Thoda aur batao — kya feel ho raha hai exactly? Milke koi raasta nikaalenge.",
    "Shukriya batane ke liye. 🙏 Yeh sab share karna asan nahi hota. Aao ek ek cheez dekhte hain. Kahan se shuru karein?",
    "Hmm, interesting. 🤔 Aur kya? Seedha dil ki baat karo — main judge nahi karta. Yahan sab anonymous hai.",
  ];

  // --- Crisis helplines ---
  static const crisisMessage = '''🚨 Main tum se care karta hoon. Please abhi call karo:

• iCall: 9152987821
• Vandrevala Foundation: 1860-2662-345 (24/7)
• NIMHANS: 080-46110007
• iCall WhatsApp: wa.me/919152987821

Tum akele nahi ho. Yeh ek brave step hai. 🙏''';

  /// Main method to get a response
  ChatResponse getResponse(String userInput) {
    final input = userInput.toLowerCase().trim();

    // Crisis check first
    if (_containsAny(input, _crisisKeywords)) {
      return ChatResponse(
        message: crisisMessage,
        isCrisis: true,
        quickReplies: ['Main theek hoon, bas frustrated tha', 'Haan, mujhe help chahiye', 'iCall call karna chahta hoon'],
      );
    }

    // Greeting
    if (_containsAny(input, _greetingKeywords)) {
      return ChatResponse(
        message: _pick(_greetingResponses),
        quickReplies: ['Exam tension hai', 'Ghar waalon ka pressure', 'Akela feel ho raha hoon', 'Bas aise hi hi karna chahta tha'],
      );
    }

    // Exam stress
    if (_containsAny(input, _examStressKeywords)) {
      return ChatResponse(
        message: _pick(_examStressResponses),
        quickReplies: ['Study tips chahiye', 'Time table kaise banayein', 'Motivation chahiye', 'Kuch aur baat karni hai'],
      );
    }

    // Career anxiety
    if (_containsAny(input, _careerKeywords)) {
      return ChatResponse(
        message: _pick(_careerResponses),
        quickReplies: ['Resume tips chahiye', 'Interview prep', 'Motivation chahiye', 'Family pressure bhi hai'],
      );
    }

    // Family pressure
    if (_containsAny(input, _familyPressureKeywords)) {
      return ChatResponse(
        message: _pick(_familyPressureResponses),
        quickReplies: ['Unse kaise baat karoon', 'Akela feel hota hai', 'Motivation chahiye', 'Exam tension bhi hai'],
      );
    }

    // Isolation
    if (_containsAny(input, _isolationKeywords)) {
      return ChatResponse(
        message: _pick(_isolationResponses),
        quickReplies: ['Dost kaise banayein', 'Ghar ki yaad aati hai', 'Depression feel ho raha hai', 'Kuch tips do'],
      );
    }

    // Academic failure
    if (_containsAny(input, _academicFailureKeywords)) {
      return ChatResponse(
        message: _pick(_academicFailureResponses),
        quickReplies: ['Aage kya karoon', 'Parents ko kaise batayein', 'Depression feel ho raha hai', 'Motivation chahiye'],
      );
    }

    // Depression
    if (_containsAny(input, _depressionKeywords)) {
      return ChatResponse(
        message: _pick(_depressionResponses),
        quickReplies: ['Professional help chahiye', 'iCall ke baare mein batao', 'Breathing exercise karo', 'Kuch aur baat karni hai'],
      );
    }

    // Anxiety
    if (_containsAny(input, _anxietyKeywords)) {
      return ChatResponse(
        message: _pick(_anxietyResponses),
        quickReplies: ['Breathing exercise karo', '5-4-3-2-1 technique', 'Professional help chahiye', 'Aur tips do'],
      );
    }

    // Motivation request
    if (_containsAny(input, _motivationKeywords)) {
      return ChatResponse(
        message: _pick(_motivationResponses),
        quickReplies: ['Ek aur quote do', 'Study tips chahiye', 'Kuch aur baat karni hai', 'Shukriya 🙏'],
      );
    }

    // Default
    return ChatResponse(
      message: _pick(_generalResponses),
      quickReplies: ['Exam tension hai', 'Career ki chinta hai', 'Ghar waalon ka pressure', 'Akela feel ho raha hoon'],
    );
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((kw) => text.contains(kw));
  }

  String _pick(List<String> list) => list[_random.nextInt(list.length)];
}
