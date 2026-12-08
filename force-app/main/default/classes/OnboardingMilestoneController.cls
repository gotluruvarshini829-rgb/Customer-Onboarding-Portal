public with sharing class OnboardingMilestoneController {

    @AuraEnabled(cacheable=true)
    public static List<Onboarding_Milestone__c> getMilestones(Id projectId) {
        return [
            SELECT Id, Name, Milestone_Status__c,
                   Milestone_Completion_Date__c
            FROM Onboarding_Milestone__c
            WHERE Onboarding_Project__c = :projectId
            ORDER BY CreatedDate ASC
        ];
    }
}