import "package:flutter_test/flutter_test.dart";
import "package:kahoot_mvp/models/question.dart";
import "package:kahoot_mvp/models/quiz.dart";

void main() {
  test("Question.fromMap parses choices", () {
    final q = Question.fromMap({
      "prompt": "Hi",
      "choices": ["a", "b", "c", "d"],
      "correctIndex": 2,
      "seconds": 10,
    });
    expect(q.prompt, "Hi");
    expect(q.correctIndex, 2);
    expect(q.choices.length, 4);
  });

  test("Quiz.fromFirestore reads nested questions", () {
    final quiz = Quiz.fromFirestore({
      "title": "T",
      "questions": [
        {
          "prompt": "p",
          "choices": ["1", "2", "3", "4"],
          "correctIndex": 0,
          "seconds": 5,
        },
      ],
    });
    expect(quiz.title, "T");
    expect(quiz.questions.length, 1);
  });
}
