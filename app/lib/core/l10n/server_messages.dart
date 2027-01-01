import 'l10n.dart';

/// The API answers in English. In Arabic, known messages are translated here;
/// anything unknown is shown as the server sent it.
class ServerMessages {
  ServerMessages._();

  static const _exact = {
    'Please check the highlighted fields.': 'يرجى مراجعة الحقول المحددة.',
    'Please log in again.': 'يرجى تسجيل الدخول مرة أخرى.',
    'You do not have access to this.': 'ليست لديك صلاحية لذلك.',
    'Record not found.': 'السجل غير موجود.',
    'The request body is not valid JSON.': 'الطلب غير صالح.',
    'This method is not allowed here.': 'هذه العملية غير مسموحة.',
    'This address does not exist.': 'هذا العنوان غير موجود.',
    'Something went wrong. Please try again.': 'حدث خطأ ما. حاول مرة أخرى.',
    'The email, password or role is not correct.':
        'البريد الإلكتروني أو كلمة المرور أو الدور غير صحيح.',
    'Too many failed logins. Please wait 15 minutes and try again.':
        'محاولات دخول فاشلة كثيرة. انتظر 15 دقيقة ثم حاول مرة أخرى.',
    'One or more students are already enrolled in a classroom.':
        'طالب أو أكثر مسجّل في صف بالفعل.',
    'This student is already in a classroom.': 'هذا الطالب مسجّل في صف بالفعل.',
    'The maximum size cannot be below the enrolled student count.':
        'لا يمكن أن تكون السعة أقل من عدد الطلاب المسجّلين.',
    'This classroom is full.': 'هذا الصف ممتلئ.',
    'A classroom with this name already exists.': 'يوجد صف بهذا الاسم.',
    'This gift type already exists.': 'نوع الهدية هذا موجود.',
    'This record already exists.': 'هذا السجل موجود.',
    'This email is already in use.': 'هذا البريد الإلكتروني مستخدم.',
    'This student has attendance records and cannot be deleted. Mark them inactive instead.':
        'لهذا الطالب سجلات حضور ولا يمكن حذفه. عيّنه كغير نشط بدلًا من ذلك.',
    'This classroom does not exist.': 'هذا الصف غير موجود.',
    'The start date must be before the end date.':
        'يجب أن يكون تاريخ البداية قبل تاريخ النهاية.',
    'The current password is not correct.': 'كلمة المرور الحالية غير صحيحة.',
    'This student is not active.': 'هذا الطالب غير نشط.',
    'Each student may only be listed once.': 'يجب ذكر كل طالب مرة واحدة فقط.',
    'Every student ID must be a whole number.':
        'يجب أن يكون رقم كل طالب رقمًا صحيحًا.',
    'One or more students do not exist.': 'طالب أو أكثر غير موجود.',
    'This surah is not in our list.': 'هذه السورة غير موجودة في القائمة.',
    'Cannot exceed the number of verses in this surah.':
        'لا يمكن تجاوز عدد آيات هذه السورة.',
    'Must be at least the from verse.': 'يجب ألا تكون قبل آية البداية.',
    'This gift type does not exist.': 'نوع الهدية هذا غير موجود.',
    'This zip code is not in our list.':
        'هذا الرمز البريدي غير موجود في القائمة.',
    'Only the teacher of this classroom can do this.':
        'هذا متاح لمعلم هذا الصف فقط.',
    'Only the teacher of this student can do this.':
        'هذا متاح لمعلم هذا الطالب فقط.',
    'This classroom was not found.': 'لم يتم العثور على هذا الصف.',
    'This student is not enrolled in this classroom.':
        'هذا الطالب غير مسجّل في هذا الصف.',
    'This student was not found.': 'لم يتم العثور على هذا الطالب.',
    'This field is required.': 'هذا الحقل مطلوب.',
    'Must be text.': 'يجب أن يكون نصًا.',
    'Must be a whole number.': 'يجب أن يكون رقمًا صحيحًا.',
    'Must be true or false.': 'قيمة غير صالحة.',
    'Must be a list.': 'يجب أن تكون قائمة.',
    'Must be a valid email.': 'يجب أن يكون بريدًا إلكترونيًا صحيحًا.',
    'Must be a valid date.': 'يجب أن يكون تاريخًا صحيحًا.',
    'Must be in the past.': 'يجب أن يكون في الماضي.',
    'Cannot be in the future.': 'لا يمكن أن يكون في المستقبل.',
    'Has the wrong format.': 'الصيغة غير صحيحة.',
  };

  static final _patterns = <(RegExp, String Function(Match))>[
    (
      RegExp(r'^Must be at least (\d+) characters\.$'),
      (m) => 'يجب ألا يقل عن ${m[1]} أحرف.',
    ),
    (
      RegExp(r'^Must be at most (\d+) characters\.$'),
      (m) => 'يجب ألا يزيد عن ${m[1]} حرفًا.',
    ),
    (RegExp(r'^Must be at least (\d+)\.$'), (m) => 'يجب ألا يقل عن ${m[1]}.'),
    (RegExp(r'^Must be at most (\d+)\.$'), (m) => 'يجب ألا يزيد عن ${m[1]}.'),
    (
      RegExp(r'^Must be between (\d+) and (\d+)\.$'),
      (m) => 'يجب أن يكون من ${m[1]} إلى ${m[2]}.',
    ),
    (RegExp(r'^Must be one of: (.+)\.$'), (m) => 'يجب أن يكون أحد: ${m[1]}.'),
  ];

  static String translate(String message) {
    if (!L10n.isArabic) return message;
    final exact = _exact[message];
    if (exact != null) return exact;
    for (final (pattern, build) in _patterns) {
      final match = pattern.firstMatch(message);
      if (match != null) return build(match);
    }
    return message;
  }
}
