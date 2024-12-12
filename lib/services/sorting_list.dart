import 'package:flutter/cupertino.dart';

void onSortChanged(String? newValue, Function sortData, void Function(String) updateSortOption) {
  updateSortOption(newValue!);
  sortData();
}

void sortData({required int tabIndex, required List internships, required List students, required List universities, required String sortOption,}) {
  if (tabIndex == 0) {
    internships.sort((a, b) {
      switch (sortOption) {
        case 'Ending First':
          return a.endingDate.compareTo(b.endingDate);
        case 'First to Begin':
          return a.startingDate.compareTo(b.startingDate);
        default:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
    });
  } else if (tabIndex == 1) {
    students.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  } else if (tabIndex == 2) {
    universities.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
}

void onScroll({required ScrollController scrollController, required bool isFetchingMore, required bool hasMoreData, required Function fetchMoreData,}) {
  if (scrollController.position.pixels >= scrollController.position.maxScrollExtent &&
      !isFetchingMore &&
      hasMoreData) {
    fetchMoreData();
  }
}

