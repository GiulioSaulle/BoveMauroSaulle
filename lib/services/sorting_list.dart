//this is to update the sort option and reload the sorting
//newValue is the value of sorting updated
void onSortChanged(String? newValue, Function sortData,
    void Function(String) updateSortOption) {
  updateSortOption(newValue!);
  sortData();
}

//this is to sort basing on the possible field passed as sortOptions
void sortData({
  required int tabIndex,
  required List internships,
  required List companies,
  required List students,
  required List universities,
  required String sortOption,
}) {
  if (tabIndex == 0) {
    internships.sort((a, b) {
      switch (sortOption) {
        case 'Ending First':
          return a.endingDate.compareTo(b.endingDate);
        case 'First to Begin':
          return a.startingDate.compareTo(b.startingDate);
        case 'Status: CVcollection':
          return a.startingDate.compareTo(b.startingDate);
        default:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
    });


  } else if (tabIndex == 1) {
    companies
        .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  } else if (tabIndex == 2) {
    students
        .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  } else if (tabIndex == 3) {
    universities
        .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
}
