import 'package:riverpod/riverpod.dart';
import 'package:tattoo/models/course.dart';
import 'package:tattoo/services/campus_dio.dart';
import 'package:tattoo/services/course/mock_course_service.dart';
import 'package:tattoo/services/course/ntut_course_service.dart';
import 'package:tattoo/services/demo_mode.dart';

/// Course schedule entry from the course selection system.
typedef ScheduleDto = ({
  /// Course offering number (e.g., "313146", "352902").
  String? number,

  /// Reference to the course with bilingual name.
  LocalizedRefDto? course,

  /// Course sequence phase/stage number (階段, e.g., "1", "2").
  int? phase,

  /// Number of credits for this course.
  double? credits,

  /// Number of hours per week.
  int? hours,

  /// Type of course (e.g., "必", "選", "通", "輔").
  String? type,

  /// References to the instructors with bilingual names.
  ///
  /// A course offering may have multiple teachers. An English name is merged
  /// only when the offering has a single teacher and the English page lists
  /// exactly one name; otherwise it is null and filled later from the teacher
  /// detail page.
  List<LocalizedRefDto>? teachers,

  /// List of class/program references with bilingual names.
  List<LocalizedRefDto>? classes,

  /// Weekly schedule as list of (day, period, classroom) entries.
  ///
  /// Each entry includes the classroom for that specific timeslot, as some
  /// courses use different rooms for different sessions.
  List<({DayOfWeek day, Period period, ReferenceDto? classroom})>? schedule,

  /// Enrollment status for special cases (e.g., "撤選" for withdrawal).
  ///
  /// Normally null for regular enrolled courses.
  String? status,

  /// Language of instruction.
  String? language,

  /// Additional remarks or notes about the course.
  String? remarks,
});

/// Data returned when looking up a course offering by number.
///
/// [schedule] contains the offering metadata and its teacher, class, classroom,
/// and timeslot relations. Header-only values come from the syllabus endpoint.
typedef CourseOfferingDto = ({
  SemesterDto semester,
  ScheduleDto schedule,
  CourseType? courseType,
  int? enrolled,
  int? withdrawn,
});

/// Course information from the course catalog.
typedef CourseDto = ({
  /// Course's unique identifier code.
  String? id,

  /// Course name in Traditional Chinese.
  String? nameZh,

  /// Course name in English.
  String? nameEn,

  /// Number of credits.
  double? credits,

  /// Number of hours per week.
  int? hours,

  /// Course description in Traditional Chinese.
  String? descriptionZh,

  /// Course description in English.
  String? descriptionEn,
});

/// Office hours time slot for a teacher.
typedef OfficeHourDto = ({
  /// Day of week.
  DayOfWeek day,

  /// Start time as (hour, minute).
  ({int hour, int minute}) startTime,

  /// End time as (hour, minute).
  ({int hour, int minute}) endTime,
});

/// Teacher profile information from the teacher schedule page.
typedef TeacherDto = ({
  /// Reference to the teacher's department.
  ReferenceDto? department,

  /// Academic title (e.g., "專任副教授", "兼任講師").
  String? title,

  /// Teacher's name in Traditional Chinese.
  String? nameZh,

  /// Teacher's name in English (from office hours page).
  String? nameEn,

  /// Total teaching hours for the semester.
  double? teachingHours,

  /// Office hours time slots.
  List<OfficeHourDto>? officeHours,

  /// Additional notes about office hours (e.g., appointment requirements).
  String? officeHoursNote,
});

/// A titled syllabus content section in source-page order.
///
/// Nested table labels are flattened into slash-delimited title paths.
typedef SyllabusSectionDto = ({
  /// Source title or flattened source-title path.
  String title,

  /// Complete section text, or null when the submitted section is blank.
  String? content,
});

/// Syllabus details from the course syllabus page (教學大綱與進度).
typedef SyllabusDto = ({
  // Header table (課程基本資料)

  /// Course type for graduation requirements (修).
  ///
  /// More accurate than course table types (必/選/通/輔).
  /// Uses symbols: ○, △, ☆, ●, ▲, ★
  CourseType? type,

  /// Number of enrolled students (人).
  int? enrolled,

  /// Number of withdrawn students (撤).
  int? withdrawn,

  // Syllabus table metadata (教學大綱與進度)

  /// Instructor's email address.
  String? email,

  /// Last updated timestamp (最後更新時間).
  DateTime? lastUpdated,

  /// Ordered content sections with source-derived titles.
  List<SyllabusSectionDto> sections,
});

/// Provides the singleton [CourseService] instance.
final courseServiceProvider = Provider<CourseService>((ref) {
  if (ref.watch(isDemoProvider)) {
    return MockCourseService();
  }
  return NtutCourseService(dio: ref.watch(campusDioFactoryProvider)());
});

/// Service for accessing NTUT's course selection and catalog system.
///
/// This service provides access to:
/// - Student course schedules and enrollment
/// - Course catalog information
/// - Teacher, classroom, and syllabus data
///
/// Authentication is required through [PortalService.sso] with
/// [PortalServiceCode.courseService] before using this service.
///
/// Data is parsed from HTML pages as NTUT does not provide a REST API.
abstract interface class CourseService {
  /// Fetches the list of available semesters for the authenticated student.
  ///
  /// Returns a list of semester identifiers (year and semester number) for which
  /// course schedules are available. The server identifies the student from the
  /// session cookie established by SSO.
  ///
  /// This method should be called before [getCourseTable] to determine which
  /// semesters have course data available.
  Future<List<SemesterDto>> getCourseSemesterList();

  /// Fetches the course schedule table for a specific student and semester.
  ///
  /// Returns a list of course offerings enrolled by the student, including:
  /// - Course details (name, credits, hours)
  /// - Schedule information (days, periods, classroom)
  /// - Teacher and class information
  /// - Enrollment status and remarks
  ///
  /// The [username] should be a student ID, and [semester] should be obtained
  /// from [getCourseSemesterList].
  ///
  /// Throws an [Exception] if no courses are found for the given semester.
  Future<List<ScheduleDto>> getCourseTable({
    required String username,
    required SemesterDto semester,
  });

  /// Fetches a course offering by its course number.
  ///
  /// Returns `null` only when the course system explicitly reports that the
  /// number does not exist. Malformed or inconsistent responses throw so that
  /// callers do not cache a server or parser failure as a missing offering.
  ///
  /// Throws an [ArgumentError] when [courseNumber] is blank.
  Future<CourseOfferingDto?> getCourseOffering(String courseNumber);

  /// Fetches detailed information about a specific course from the catalog.
  ///
  /// Returns course details including bilingual names, descriptions, credits,
  /// and hours per week.
  ///
  /// The [courseId] should be a course code obtained from the `course.id` field
  /// of a [ScheduleDto].
  ///
  /// Throws an [Exception] if the course details table is not found.
  Future<CourseDto> getCourse(String courseId);

  /// Fetches detailed information about a specific teacher.
  ///
  /// Returns teacher profile information including department, title, and
  /// office hours for the given [teacherId] in a specific [semester].
  ///
  /// The [teacherId] should be a teacher code obtained from the id of an entry
  /// in the `teachers` field of a [ScheduleDto].
  Future<TeacherDto> getTeacher({
    required String teacherId,
    required SemesterDto semester,
  });

  /// Fetches detailed information about a specific classroom.
  ///
  /// Returns classroom information including location and schedule for the given
  /// [classroomId] in a specific [semester].
  ///
  /// This method is not yet implemented.
  Future getClassroom({
    required String classroomId,
    required SemesterDto semester,
  });

  /// Fetches the detailed syllabus for a course offering in [language].
  ///
  /// Returns every source-page section in order, or `null` when the authoring
  /// teacher hasn't submitted one yet (the page shows 尚未登錄).
  ///
  /// The [courseNumber] should be a course offering number (e.g., "346774"),
  /// and [teacherId] is the authoring teacher's ID (one of the `teachers` IDs
  /// of a [ScheduleDto]).
  ///
  /// Throws an [Exception] if the syllabus tables are not found.
  Future<SyllabusDto?> getSyllabus({
    required String courseNumber,
    required String teacherId,
    required SyllabusLanguage language,
  });
}
