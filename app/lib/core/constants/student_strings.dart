class StudentStrings {
  StudentStrings._();

  static const students = 'Students';
  static const searchHint = 'Search by name or ID';
  static const all = 'All';
  static String count(int n) => n == 1 ? '1 student' : '$n students';
  static const emptyList = 'No students yet. Add the first one.';
  static const emptySearch = 'No students match your search.';
  static const addStudent = 'Add Student';
  static const editStudent = 'Edit Student';
  static const saveStudent = 'Save Student';
  static const firstName = 'First name';
  static const lastName = 'Last name';
  static const firstNameHint = 'e.g. Ahmad';
  static const lastNameHint = 'e.g. Haddad';
  static const birthDate = 'Date of birth';
  static const selectDate = 'Select date';
  static const gender = 'Gender';
  static const male = 'Male';
  static const female = 'Female';
  static const phone = 'Phone number';
  static const phoneHint = '07X XXX XXXX';
  static const street = 'Street';
  static const streetHint = 'Street name';
  static const zipCode = 'Zip code';
  static const unknownZip = 'Unknown zip code';
  static const classroom = 'Classroom';
  static const chooseClassroom = 'Choose a classroom';
  static const noClassroom = 'No classroom';
  static const full = 'full';
  static const studentSaved = 'Student saved';
  static const profile = 'Student Profile';
  static String idLine(int id) => 'ID $id';
  static String classLine(String name) => 'Class $name';
  static String ageLine(int age) => 'Age $age';
  static const active = 'Active';
  static const inactive = 'Inactive';
  static const surahs = 'Surahs';
  static const attendance = 'Attendance';
  static const gifts = 'Gifts';
  static const progress = 'Progress';
  static const addProgress = 'Add Progress';
  static const giveGift = 'Give Gift';
  static const edit = 'Edit';
  static const markInactive = 'Mark inactive';
  static const markActive = 'Mark active';
  static const delete = 'Delete';
  static const deleteTitle = 'Delete student?';
  static const deleteMessage =
      'This removes the student and their progress and gifts. This cannot be undone.';
  static const cannotDeleteTitle = 'Cannot delete student';
  static const cannotDeleteMessage =
      'This student has attendance records, so they cannot be deleted. You can mark them as inactive instead.';
  static const deleted = 'Student deleted';
  static const markedInactive = 'Student marked inactive';
  static const markedActive = 'Student marked active';
  static String cityLine(String city) => 'City: $city';
}
