import { LightningElement } from 'lwc';
import searchProjects from '@salesforce/apex/OnboardingProjectSearchController.searchProjects';

const COLUMNS = [
    { label: 'Project Number', fieldName: 'Name', type: 'text' },
    { label: 'Status', fieldName: 'Project_Status__c', type: 'text' },
    {
        label: 'Contract Value',
        fieldName: 'Contract_Value__c',
        type: 'currency'
    },
    { label: 'Priority', fieldName: 'Priority__c', type: 'text' },
    { label: 'Risk Level', fieldName: 'Risk_Level__c', type: 'text' }
];

export default class ProjectSearch extends LightningElement {
    columns = COLUMNS;
    projects = [];
    searchText = '';
    error;
    isLoading = false;
    hasSearched = false;

    handleSearchChange(event) {
        this.searchText = event.target.value;
    }

    async handleSearch() {
        if (!this.searchText.trim()) {
            this.projects = [];
            this.error = 'Enter a project number or name to search.';
            this.hasSearched = false;
            return;
        }

        this.isLoading = true;
        this.error = undefined;
        this.hasSearched = true;

        try {
            this.projects = await searchProjects({
                searchText: this.searchText
            });
        } catch (error) {
            this.projects = [];
            this.error =
                error.body && error.body.message
                    ? error.body.message
                    : 'Unable to search projects.';
        } finally {
            this.isLoading = false;
        }
    }

    handleClear() {
        this.searchText = '';
        this.projects = [];
        this.error = undefined;
        this.hasSearched = false;
    }

    get hasProjects() {
        return this.projects.length > 0;
    }

    get showNoResults() {
        return this.hasSearched &&
            !this.isLoading &&
            !this.hasProjects &&
            !this.error;
    }
}