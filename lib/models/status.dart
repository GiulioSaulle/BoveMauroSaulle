import '../../models/internship.dart';

// Status enumeration
class Status {
  // New statuses
  static const String ongoing = 'Ongoing';
  static const String savedAsDraft = 'SavedAsDraft'; // optional
  static const String cvCollection = 'CVcollection';
  static const String interviewing = 'Interviewing';
  static const String changingTerms = 'ChangingTerms';
  static const String offerMade = 'OfferMade';
  static const String reconsiderCandidates = 'ReconsiderCandidates';
  static const String completed = 'Completed';
  static const String archived = 'Archived';

  static const List<String> allStatuses = [
    interviewing,
    ongoing,
    savedAsDraft,
    cvCollection,
    changingTerms,
    offerMade,
    reconsiderCandidates,
    completed,
    archived,
  ];
}

class ChangeStatusPage {
  final Internship internship;
  final String previousStatus;

  ChangeStatusPage({required this.internship, required this.previousStatus});

}
