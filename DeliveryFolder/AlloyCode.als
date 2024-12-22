enum Status { NotExistent, SavedAsDraft, CVcollection, Interviewing, ReconsideringCandidates, OfferMade, Ongoing, Completed, Archived }

var sig Student {
  var university : one University
}
sig Company {}
var sig University{}

var sig Feedback {
	// below the series of person/entity that could have written this Feedback.
    var givenByStudent: lone Student, 
    var givenByUniversity: lone University,
    var givenByCompany: lone Company,
}

sig Internship {
    var status: one Status,
	var applicants : set Student,
	var offerMadeTo : lone Student,
    var student: lone Student, // the student that actually accepts the internship.
	var monitoredBy : lone University,
    company: one Company, 
    var feedbacks: set Feedback
}
 

//INTERNSHIP STATUS PREDICATES AND CONSTRAINTS. 

pred saveAsDraft(i: Internship) {
    i.status = NotExistent implies i.status' = SavedAsDraft

}

// Two ways to publish:
// 1. Publish an offer that was already saved as draft
pred publishInternship1(i: Internship) {
    i.status = SavedAsDraft implies i.status' = CVcollection

}

// 2. Create an internship and post it immediately
pred publishInternship2(i: Internship) {
    i.status = NotExistent implies i.status' = CVcollection

}

pred startToInterview(i: Internship) {
    i.status = CVcollection implies i.status' = Interviewing

}

pred makeOffer(i: Internship) {
    i.status = Interviewing implies i.status' = OfferMade

}

pred reconsiderCadidates(i: Internship) {
    i.status = OfferMade implies i.status' = ReconsideringCandidates

}

pred remakeOffer(i: Internship) {
    i.status = ReconsideringCandidates implies i.status' = OfferMade

}

pred startInternship(i: Internship) {
    (i.status = OfferMade) implies (i.status' = Ongoing) 
}

pred completeInternship(i: Internship) {
    i.status = Ongoing implies i.status' = Completed
}

pred archiveInternship(i: Internship) {
    i.status = Completed implies i.status' = Archived
}

pred stayArchived(i: Internship) {
    i.status = Archived implies i.status' = Archived
}

pred doNothing(i: Internship) {
    i.status' = i.status

}

// A fact that ensures all transitions hold at every step in the trace.
fact transitions {
    always {
        all i: Internship |
            (saveAsDraft[i] or publishInternship2[i] or doNothing[i])
            and (publishInternship1[i] or doNothing[i])
            and (startToInterview[i] or doNothing[i])
            and (makeOffer[i] or doNothing[i])
            and (startInternship[i] or reconsiderCadidates[i])
            and (remakeOffer[i] or doNothing[i])
            and (completeInternship[i] or doNothing[i])
            and (archiveInternship[i] or doNothing[i])
            and stayArchived[i]
    }
}


// A fact that ensures that every step should be significant
fact atLeastSomethingShoudHappen {
    always {
        some i: Internship |
            (saveAsDraft[i] or publishInternship2[i])
            and (publishInternship1[i])
            and (startToInterview[i])
            and (makeOffer[i])
            and (startInternship[i] or reconsiderCadidates[i])
            and (completeInternship[i])
            and (archiveInternship[i])
            and stayArchived[i]
            and (remakeOffer[i])
    }
}

// Initial condition: at the start, all internships are NotExistent.
fact initialState {
    once (all i: Internship | i.status = NotExistent and i.student = none and i.feedbacks = none)
	
}

// Every internship that gets published needs to be archived eventually.
fact FinalState {
    always (all i:Internship | i.status = CVcollection implies after (eventually i.status = Archived))
}

//STUDENT CONSTRAINTS 
//In the CvCollectionPhase the company accepts some applicants. 
//Here we make the assumption some CV are recollect
fact applicants{
	always{
		all i: Internship |	(i.status in (CVcollection + Interviewing + ReconsideringCandidates + OfferMade)) iff 
		(i.applicants != none)
	}
}

//No other applicants after CVCollection. The applicants should be the one 
//that were present when the CvCollection was closed 
fact  NoOtherCVAfterCVCollect{
	always{
		all i: Internship |	(i.status = CVcollection and i.status' = Interviewing) implies 
		(i.applicants = i.applicants' ) until (i.status' = Ongoing)
	}

}

// An offer needs to be made to a student when we are in the status of "OfferMade"
fact  OfferMadeToAStudent{
	always{
		all i: Internship |	(i.status = OfferMade ) iff (i.offerMadeTo != none)
	}

}

//Once an offer has been made to a student and the student has rejected it the same company can't send the same 
//offer to the same student. 
fact NoOfferTwice {
    always {
        all i: Internship | all s : Student |
            (i.offerMadeTo' = s) =>  
            (not once (i.offerMadeTo = s )) 
    }
}

// We make sure that the student to whom the internship is offered was previously one that applied
// and did the interview
fact selectedStudent {
    always {
        all i: Internship | all s : Student |
            (i.offerMadeTo = s) => 
            (once (s in i.applicants and i.status = Interviewing)) 
    }
}


//It cannot be presented twice the offer for the same internship to the same student
fact NoTwiceOffer {
    always {
        all i: Internship | all s : Student |
            (i.student = s) => 
            (once (s in i.offerMadeTo and i.student'=s))
    }
}

//the student that accepts the position should be the one to which it was sent the 
//last offer. 
fact StudentAccepts {
    always {
        all i: Internship | all s : Student |
            (i.student = s) => 
            (once (s in i.offerMadeTo and i.student'=s))
    }
}


//Student should be assigned when passing to ongoing.
fact fromOngoingStudent{
    always (all i: Internship |
        (i.status in Ongoing + Completed + Archived) implies i.student != none
    )
}

// In the interview process no student should be matched with an internship
fact beforeOngoingNoStudentNoUni{
 	always (all i: Internship |
        (i.status in  NotExistent + SavedAsDraft + CVcollection + Interviewing + ReconsideringCandidates + OfferMade) implies
		(i.student = none and i.monitoredBy=none)
    )
}

// Once a student is assigned in Ongoing, Completed, or Archived, it cannot change:
// If the internship has a student at any point, that student remains the same in the next state.
fact studentOnceAssignedStays {
    always {
        all i: Internship |
            (i.student != none) implies (i.student' = i.student)
    }
}

// Each student can take part to at max 1 internship: 
fact singleOngoingInternship {
	always(
   	 all s: Student | 
	        #{i: Internship | i.student = s and (i.status = Ongoing or i.status = Completed)} <= 1
	) 
}

//UNIVERSITY CONSTRAINTS

//University should monitor all and only the internship that are followe by his student 
fact univeristyMonitoring{
	always (all i: Internship |
        (i.student != none) implies (i.monitoredBy = i.student.university))  
  
}


// since we will require an istitutional email we will make the assumption
// an account of a student does not change university
fact studentDoesNotChangeUniversity{
	always(
		 all s: Student | 
	        s.university'=s.university
	) 
}


//FEEDBACK CONSTRAINTS

// A feedback must be writen by exactly one person/entity. 
fact feedbackExclusivity {
	always(
   	 all f: Feedback |
	        ((f.givenByUniversity != none) <=> (f.givenByStudent=none and f.givenByCompany=none)) and 
			((f.givenByStudent != none) <=> (f.givenByUniversity=none and f.givenByCompany=none)) and 
			((f.givenByCompany != none) <=> (f.givenByStudent=none and f.givenByUniversity=none))  
	) 
}

// feedback should be given by entity that are related to that internship 
fact feedbackPermission {
    always (
        all f: Feedback | 
            ((f.givenByUniversity != none) => 
                (one i: Internship | (f in i.feedbacks) and i.monitoredBy = f.givenByUniversity)) and 
            ((f.givenByStudent != none) => 
                (one i: Internship | (f in i.feedbacks) and i.student = f.givenByStudent)) and 
            ((f.givenByCompany != none) => 
                (one i: Internship | (f in i.feedbacks) and i.company = f.givenByCompany))
    )
}



// Add comment (feedback) only when Ongoing or Completed:
// If feedback changes from one step to another (i.feedback' != i.feedback), 
// the internship must be Ongoing or Completed at that step
// and the previous messages should remain where they were.
fact feedbackAddingAllowed {
    always {
        all i: Internship |
            (i.feedbacks' != i.feedbacks) implies 
			((i.status in Ongoing + Completed) and (i.status' in Ongoing + Completed))
    }
}

//Once a feedback has been given the system stores it and you cannot remove it. 
fact NofeedbackRemoval {
    always {
        all i: Internship |
            (i.feedbacks' != i.feedbacks) implies 
			(i.feedbacks in i.feedbacks')
    }
}


fact NofeedbackChanges {
    always {
        all f: Feedback |
            f'=f and 
			f.givenByStudent'=f.givenByStudent and
			f.givenByUniversity'=f.givenByUniversity and
			f.givenByCompany'=f.givenByCompany
    }
}

// Each feedback belongs to exactly one internship:
fact uniqueFeedback {
    always {
        all f: Feedback |
            one i: Internship | f in i.feedbacks
    }
}


//ASSERTION

// This assert that archived internship remains in this state. you can deduce this by 
// the way we described the state. 
assert NoInternshipReopening {
    always (all i:Internship | i.status=Archived implies after i.status=Archived)
}

// This assertion is needed to guarantee that the FSM we implemented with the predicate
// works as intended. This 
assert noSkippingIntermediateStates {
    always (all i: Internship |
        // If we are in SavedAsDraft, we must have once been NotExistent
        (i.status = SavedAsDraft implies once i.status = NotExistent)
        
        and
        // If we are in CVcollection, we must have once been either NotExistent or SavedAsDraft.
        // Since CVcollection can come from NotExistent (direct publish) or from SavedAsDraft,
        // it must at least have passed through NotExistent at the start.
        (i.status = CVcollection implies (once i.status = NotExistent))
        
        and
        // If we are in Interviewing, we must have once been in CVcollection
        (i.status = Interviewing implies once i.status = CVcollection)
        
        and
        // If we are in OfferMade, we must have once been in Interviewing (direct path) 
        // or ReconsiderCandidates (loop back). But for the loob back to be true it must be that
		// at least an initial proposal must be done, thus, to ever reach OfferMade, we must have Interviewing in the past.
        (i.status = OfferMade implies once i.status = Interviewing)
        
        and
        // If we are in ReconsiderCandidates, we must have once been in OfferMade.
        // Although ReconsiderCandidates can loop back to OfferMade multiple times,
        // the initial entry to this loop still required passing through OfferMade (and thus Interviewing before that).
        (i.status = ReconsideringCandidates implies once i.status = OfferMade)
        
        and
        // If we are in Ongoing, we must have once been in OfferMade (which in turn implies having passed Interviewing).
        (i.status = Ongoing implies once i.status = OfferMade)
        
        and
        // If we are in Completed, we must have once been Ongoing.
        (i.status = Completed implies once i.status = Ongoing)
        
        and
        // If we are in Archived, we must have once been Completed.
        (i.status = Archived implies once i.status = Completed)
    )
}




// Once stored there is no message lost. This assertion can be derived from the facts: 
// 1. feedbackAddingAllowed: feedback can be added just when we are in ongoing and completed states  
// 2. NofeedbackRemoval: once the internship is online it cannot be removed 
// 3. assert NoInternshipReopening: once the internship is in archieved it cannot go to previous states
// This is important to guarantee R24: Maintain records of student internship histories for feedback 
// and statistical analysis.   
assert NoFeedbackLost {
    always (all i:Internship | i.status=Archived implies always(i.feedbacks = i.feedbacks'))
}


//With Unique feedback using the construct one we did not only impose that 
//a feedback must connected to at max an internship but exactly one and this means
//a feedback exists just when attached to an internship as also indicated in the 
//class diagram
assert NoOrphanedFeedbacks {
    always {
        all f: Feedback | some i: Internship | f in i.feedbacks
    }
}


//even though not strictly necessaire for our simulation it is more significant to have some more constraints
pred significantExample {
    // To show that some feedback that are not necessaire are actually added in our simulation 
    always (all i: Internship | i.status = Archived implies after i.feedbacks != none)
    
    // Require that at some point in the trace, every state is reached by at least one internship.
    once (some i: Internship | i.status = NotExistent)
    and eventually (some i: Internship | i.status = SavedAsDraft)
    and eventually (some i: Internship | i.status = CVcollection)
    and eventually (some i: Internship | i.status = Interviewing)
    and eventually (some i: Internship | i.status = ReconsideringCandidates)
    and eventually (some i: Internship | i.status = OfferMade)
    and eventually (some i: Internship | i.status = Ongoing)
    and eventually (some i: Internship | i.status = Completed)
    and eventually (some i: Internship | i.status = Archived) and



	//It is out of scope for this brief example to model the fact a university can
	//unsubscribe so we impose that university that appears in this example remains
	always ( all u:University | after (one u1:University | u=u1))

	//even though possible for this example we would like to not let student
	//delete his/her account 
	always ( all s:Student | after (one s1:Student | s=s1))
	

	//Preferrebly we have more than one applicants per internship 
	all i:Internship | eventually (#i.applicants > 1)


}


// Run with given scope
run significantExample for 12 but exactly 2 Internship,  4 Student, 2 Company, 2 University, 4 Feedback, exactly 11 steps
