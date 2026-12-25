/// Config-backed, bilingual prompts for the local Demo self-declaration.
/// The sample prompts collect no clinical conclusion and never gate signup.
class HealthQuestionSet {
  const HealthQuestionSet({required this.version, required this.questions});

  factory HealthQuestionSet.fromConfiguration(Map<String, Object?> config) {
    final raw = config['questions'];
    if (raw is! List) {
      return HealthQuestionSet(
        version: config['version'] as String? ?? 'configured',
        questions: const [],
      );
    }
    return HealthQuestionSet(
      version: config['version'] as String? ?? 'configured',
      questions: raw
          .whereType<Map<Object?, Object?>>()
          .map(
            (entry) => HealthQuestion.fromMap(Map<String, Object?>.from(entry)),
          )
          .where((question) => question.id.isNotEmpty)
          .toList(growable: false),
    );
  }

  final String version;
  final List<HealthQuestion> questions;

  Map<String, Object?> toMap() => {
    'version': version,
    'questions': questions.map((question) => question.toMap()).toList(),
  };

  static const demoSample = HealthQuestionSet(
    version: 'demo-sample-oq03-v1',
    questions: [
      HealthQuestion(
        id: 'health_concern',
        english:
            'Is there a health concern you would like to '
            'discuss with blood bank staff?',
        urdu:
            'کیا آپ صحت سے متعلق کوئی بات بلڈ بینک کے '
            'عملے سے کرنا چاہتے ہیں؟',
      ),
      HealthQuestion(
        id: 'health_change',
        english:
            'Have you noticed a change in your health '
            'that you would like staff to know about?',
        urdu:
            'کیا آپ کی صحت میں کوئی ایسی تبدیلی آئی ہے جس کے '
            'بارے میں آپ عملے کو بتانا چاہتے ہیں؟',
      ),
      HealthQuestion(
        id: 'medicines',
        english:
            'Are you taking any medicines you would like '
            'to tell staff about?',
        urdu:
            'کیا آپ کوئی ایسی دوا لے رہے ہیں جس کے بارے '
            'میں آپ عملے کو بتانا چاہتے ہیں؟',
      ),
      HealthQuestion(
        id: 'medical_care',
        english:
            'Have you had medical care or a procedure '
            'you would like to mention?',
        urdu:
            'کیا آپ نے ایسا علاج یا طبی عمل کروایا ہے '
            'جس کا ذکر آپ کرنا چاہتے ہیں؟',
      ),
      HealthQuestion(
        id: 'illness',
        english:
            'Have you had an illness you would like to '
            'discuss with staff?',
        urdu:
            'کیا آپ کو کوئی ایسی بیماری ہوئی ہے جس پر '
            'آپ عملے سے بات کرنا چاہتے ہیں؟',
      ),
      HealthQuestion(
        id: 'vaccination',
        english:
            'Have you had a vaccination you would like '
            'to mention to staff?',
        urdu:
            'کیا آپ نے کوئی ویکسین لگوائی ہے جس کا ذکر '
            'آپ عملے سے کرنا چاہتے ہیں؟',
      ),
      HealthQuestion(
        id: 'travel',
        english:
            'Is there any recent travel you would like '
            'to tell staff about?',
        urdu:
            'کیا آپ نے حال ہی میں ایسا سفر کیا ہے جس کے '
            'بارے میں آپ عملے کو بتانا چاہتے ہیں؟',
      ),
      HealthQuestion(
        id: 'previous_donation',
        english:
            'Would you like to discuss a previous '
            'donation with staff?',
        urdu:
            'کیا آپ اپنے پچھلے عطیے کے بارے میں '
            'عملے سے بات کرنا چاہتے ہیں؟',
      ),
      HealthQuestion(
        id: 'private_discussion',
        english:
            'Would you prefer to speak privately with '
            'blood bank staff about your answers?',
        urdu:
            'کیا آپ اپنے جوابات کے بارے میں بلڈ بینک کے '
            'عملے سے نجی طور پر بات کرنا چاہیں گے؟',
      ),
    ],
  );
}

class HealthQuestion {
  const HealthQuestion({
    required this.id,
    required this.english,
    required this.urdu,
  });

  factory HealthQuestion.fromMap(Map<String, Object?> map) => HealthQuestion(
    id: map['id'] as String? ?? '',
    english: map['en'] as String? ?? '',
    urdu: map['ur'] as String? ?? '',
  );

  final String id;
  final String english;
  final String urdu;

  Map<String, Object?> toMap() => {'id': id, 'en': english, 'ur': urdu};

  String text({required bool urdu}) => urdu ? this.urdu : english;
}
