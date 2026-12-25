/// 경로는 여기 한 곳에만 적는다.
abstract final class GiftPaths {
  static const home = '/';
  static const people = '/people';
  static const records = '/records';

  static const newPerson = '/people/new';
  static const importContacts = '/people/import';
  static const newRecord = '/records/new';

  static String person(String id) => '/people/$id';
  static String editPerson(String id) => '/people/$id/edit';
  static String record(String id) => '/records/$id';
  static String newRecordFor(String personId) =>
      Uri(path: newRecord, queryParameters: {'person': personId}).toString();
}
