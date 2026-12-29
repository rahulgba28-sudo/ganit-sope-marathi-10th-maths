class Curriculum {
  final String appTitle;
  final String subtitle;
  final List<SectionInfo> sections;
  final List<Chapter> chapters;
  final List<FormulaItem> formulas;
  final List<String> encouragements;

  const Curriculum({
    required this.appTitle,
    required this.subtitle,
    required this.sections,
    required this.chapters,
    required this.formulas,
    required this.encouragements,
  });

  factory Curriculum.fromJson(Map<String, dynamic> json) {
    return Curriculum(
      appTitle: json['appTitle'] as String,
      subtitle: json['subtitle'] as String,
      sections: (json['sections'] as List<dynamic>)
          .map((e) => SectionInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      chapters: (json['chapters'] as List<dynamic>)
          .map((e) => Chapter.fromJson(e as Map<String, dynamic>))
          .toList(),
      formulas: (json['formulas'] as List<dynamic>)
          .map((e) => FormulaItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      encouragements: (json['encouragements'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );
  }

  SectionInfo sectionById(String id) {
    return sections.firstWhere((s) => s.id == id, orElse: () => sections.first);
  }
}

class SectionInfo {
  final String id;
  final String title;
  final String badge;
  final String subtitle;
  final int colorValue;

  const SectionInfo({
    required this.id,
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.colorValue,
  });

  factory SectionInfo.fromJson(Map<String, dynamic> json) {
    final hex = (json['color'] as String).replaceFirst('#', '');
    return SectionInfo(
      id: json['id'] as String,
      title: json['title'] as String,
      badge: json['badge'] as String,
      subtitle: json['subtitle'] as String,
      colorValue: int.parse('FF$hex', radix: 16),
    );
  }
}

class Chapter {
  final String id;
  final String sectionId;
  final String number;
  final String title;
  final String bookPages;
  final List<String> practiceSets;
  final String difficulty;
  final int estimatedMinutes;
  final String diagramType;
  final String whyLearn;
  final String prerequisite;
  final List<ConceptItem> concepts;
  final List<String> commonMistakes;
  final List<WorkedExample> workedExamples;
  final List<QuizQuestion> quiz;
  final RealLifeInfo? realLife;

  const Chapter({
    required this.id,
    required this.sectionId,
    required this.number,
    required this.title,
    required this.bookPages,
    required this.practiceSets,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.diagramType,
    required this.whyLearn,
    required this.prerequisite,
    required this.concepts,
    required this.commonMistakes,
    required this.workedExamples,
    required this.quiz,
    this.realLife,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'] as String,
      sectionId: json['sectionId'] as String,
      number: json['number'] as String,
      title: json['title'] as String,
      bookPages: json['bookPages'] as String,
      practiceSets: (json['practiceSets'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      difficulty: json['difficulty'] as String,
      estimatedMinutes: json['estimatedMinutes'] as int,
      diagramType: json['diagramType'] as String,
      whyLearn: json['whyLearn'] as String,
      prerequisite: json['prerequisite'] as String,
      concepts: (json['concepts'] as List<dynamic>)
          .map((e) => ConceptItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      commonMistakes: (json['commonMistakes'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      workedExamples: (json['workedExamples'] as List<dynamic>)
          .map((e) => WorkedExample.fromJson(e as Map<String, dynamic>))
          .toList(),
      quiz: (json['quiz'] as List<dynamic>)
          .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
      realLife: json['realLife'] == null
          ? null
          : RealLifeInfo.fromJson(json['realLife'] as Map<String, dynamic>),
    );
  }
}

class RealLifeInfo {
  final String image;
  final String headline;
  final String whyUse;
  final List<RealLifePlace> places;
  final String tryThink;

  const RealLifeInfo({
    required this.image,
    required this.headline,
    required this.whyUse,
    required this.places,
    required this.tryThink,
  });

  factory RealLifeInfo.fromJson(Map<String, dynamic> json) {
    return RealLifeInfo(
      image: json['image'] as String,
      headline: json['headline'] as String,
      whyUse: json['whyUse'] as String,
      places: (json['places'] as List<dynamic>)
          .map((e) => RealLifePlace.fromJson(e as Map<String, dynamic>))
          .toList(),
      tryThink: json['tryThink'] as String,
    );
  }
}

class RealLifePlace {
  final String title;
  final String detail;

  const RealLifePlace({
    required this.title,
    required this.detail,
  });

  factory RealLifePlace.fromJson(Map<String, dynamic> json) {
    return RealLifePlace(
      title: json['title'] as String,
      detail: json['detail'] as String,
    );
  }
}

class ConceptItem {
  final String title;
  final String simpleExplanation;
  final String formula;
  final List<String> symbolMeanings;
  final String analogy;

  const ConceptItem({
    required this.title,
    required this.simpleExplanation,
    required this.formula,
    required this.symbolMeanings,
    required this.analogy,
  });

  factory ConceptItem.fromJson(Map<String, dynamic> json) {
    return ConceptItem(
      title: json['title'] as String,
      simpleExplanation: json['simpleExplanation'] as String,
      formula: json['formula'] as String,
      symbolMeanings: (json['symbolMeanings'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      analogy: json['analogy'] as String,
    );
  }
}

class WorkedExample {
  final String title;
  final String source;
  final String problem;
  final List<String> steps;
  final String answer;

  const WorkedExample({
    required this.title,
    required this.source,
    required this.problem,
    required this.steps,
    required this.answer,
  });

  factory WorkedExample.fromJson(Map<String, dynamic> json) {
    return WorkedExample(
      title: json['title'] as String,
      source: json['source'] as String,
      problem: json['problem'] as String,
      steps: (json['steps'] as List<dynamic>).map((e) => e as String).toList(),
      answer: json['answer'] as String,
    );
  }
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int answerIndex;
  final String hint;
  final String explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.hint,
    required this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'] as String,
      options: (json['options'] as List<dynamic>).map((e) => e as String).toList(),
      answerIndex: json['answerIndex'] as int,
      hint: json['hint'] as String,
      explanation: json['explanation'] as String,
    );
  }
}

class FormulaItem {
  final String chapterId;
  final String sectionId;
  final String chapterTitle;
  final String chapterNumber;
  final String title;
  final String formula;
  final String note;

  const FormulaItem({
    required this.chapterId,
    required this.sectionId,
    required this.chapterTitle,
    required this.chapterNumber,
    required this.title,
    required this.formula,
    required this.note,
  });

  factory FormulaItem.fromJson(Map<String, dynamic> json) {
    return FormulaItem(
      chapterId: json['chapterId'] as String,
      sectionId: json['sectionId'] as String,
      chapterTitle: json['chapterTitle'] as String,
      chapterNumber: json['chapterNumber'] as String,
      title: json['title'] as String,
      formula: json['formula'] as String,
      note: json['note'] as String,
    );
  }
}
