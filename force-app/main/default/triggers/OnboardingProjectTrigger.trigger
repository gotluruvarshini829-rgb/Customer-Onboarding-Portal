trigger OnboardingProjectTrigger on Onboarding_Project__c (before insert, before update) {

    for (Onboarding_Project__c project : Trigger.new) {

        if (project.Contract_Value__c != null &&
            project.Contract_Value__c < 0) {
            project.addError('Contract Value cannot be negative.');
        }

        if (project.Start_Date__c != null &&
            project.Target_Completion_Date__c != null &&
            project.Target_Completion_Date__c < project.Start_Date__c) {
            project.addError(
                'Target Completion Date cannot be earlier than Start Date.'
            );
        }

        if (project.Actual_Completion_Date__c != null &&
            project.Start_Date__c != null &&
            project.Actual_Completion_Date__c < project.Start_Date__c) {
            project.addError(
                'Actual Completion Date cannot be earlier than Start Date.'
            );
        }
    }
}