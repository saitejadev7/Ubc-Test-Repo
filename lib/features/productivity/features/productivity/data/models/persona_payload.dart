class PersonaPayload {
  final String? name;
  final String? occupation;
  final String? mainTask;
  final String? bedTime;
  final String? wakeTime;
  final String? transportMethod;
  final Map<String, dynamic>? workStyleAnswers;
  final Map<String, dynamic>? preferences;
  final Map<String, dynamic>? habits;

  const PersonaPayload({
    this.name,
    this.occupation,
    this.mainTask,
    this.bedTime,
    this.wakeTime,
    this.transportMethod,
    this.workStyleAnswers,
    this.preferences,
    this.habits,
  });

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (occupation != null) data['occupation'] = occupation;
    if (mainTask != null) data['main_task'] = mainTask;
    if (bedTime != null) data['bed_time'] = bedTime;
    if (wakeTime != null) data['wake_time'] = wakeTime;
    if (transportMethod != null) data['transport_method'] = transportMethod;
    if (workStyleAnswers != null) data['work_style_answers'] = workStyleAnswers;
    if (preferences != null) data['preferences'] = preferences;
    if (habits != null) data['habits'] = habits;
    return data;
  }
}