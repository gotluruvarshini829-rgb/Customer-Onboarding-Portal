import { LightningElement, wire } from 'lwc';
import getAtRiskProjects from '@salesforce/apex/OnboardingProjectHealthController.getAtRiskProjects';

const COLUMNS = [
    { label: 'Project Number', fieldName: 'Name', type: 'text' },
    { label: 'Project Status', fieldName: 'Project_Status__c', type: 'text' },
    { label: 'Risk Level', fieldName: 'Risk_Level__c', type: 'text' },
    { label: 'Priority', fieldName: 'Priority__c', type: 'text' },
    {
        label: 'Contract Value',
        fieldName: 'Contract_Value__c',
        type: 'currency'
    }
];

export default class ProjectHealth extends LightningElement {
    columns = COLUMNS;
    projects = [];
    error;
    isLoading = true;

    @wire(getAtRiskProjects)
    wiredProjects({ data, error }) {
        if (data) {
            this.projects = data;
            this.error = undefined;
            this.isLoading = false;
        } else if (error) {
            this.projects = [];
            this.error =
                error.body && error.body.message
                    ? error.body.message
                    : 'Unable to load at-risk projects.';
            this.isLoading = false;
        }
    }

    get hasProjects() {
        return this.projects.length > 0;
    }

    get hasNoProjects() {
        return !this.isLoading &&
            !this.error &&
            this.projects.length === 0;
    }
}