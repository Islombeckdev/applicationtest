import "../models/question.dart";
import "../models/quiz.dart";

Quiz demoQuiz() {
  return Quiz(
    title: "Demo quiz",
    questions: [
      Question(
        prompt: "2 + 2 nechaga teng?",
        choices: ["3", "4", "5", "22"],
        correctIndex: 1,
        seconds: 20,
      ),
      Question(
        prompt: "O‘zbekiston poytaxti qayer?",
        choices: ["Samarqand", "Buxoro", "Toshkent", "Namangan"],
        correctIndex: 2,
        seconds: 20,
      ),
      Question(
        prompt: "Dunyoda eng katta okean qaysi?",
        choices: ["Atlantika", "Hind", "Tinch", "Shimoliy Muz"],
        correctIndex: 2,
        seconds: 25,
      ),
      Question(
        prompt: "Flutter qaysi tilda yoziladi?",
        choices: ["Java", "Kotlin", "Dart", "Swift"],
        correctIndex: 2,
        seconds: 20,
      ),
      Question(
        prompt: "1 daqiqa necha soniya?",
        choices: ["30", "60", "100", "120"],
        correctIndex: 1,
        seconds: 15,
      ),
    ],
  );
}

