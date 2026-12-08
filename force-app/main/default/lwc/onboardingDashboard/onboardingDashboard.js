import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getProjects from '@salesforce/apex/OnboardingProjectController.getProjects';

const COLUMNS = [
    { label: 'Project Number', fieldName: 'Name', type: 'text' },
    { label: 'Contract Value', fieldName: 'Contract_Value__c', type: 'currency' },
    { label: 'Project Status', fieldName: 'Project_Status__c', type: 'text' },
    { label: 'Priority', fieldName: 'Priority__c', type: 'text' },
    { label: 'Risk Level', fieldName: 'Risk_Level__c', type: 'text' }
];

const STATUS_OPTIONS = [
    { label: 'All Projects', value: 'All' },
    { label: 'Draft', value: 'Draft' },
    { label: 'Submitted', value: 'Submitted' },
    { label: 'Approved', value: 'Approved' },
    { label: 'Rejected', value: 'Rejected' },
    { label: 'Completed', value: 'Completed' }
];

export default class OnboardingDashboard extends LightningElement {
    projects = [];
    columns = COLUMNS;
    statusOptions = STATUS_OPTIONS;
    selectedStatus = 'All';
    searchTerm = '';
    error;
    isLoading = true;
    wiredProjectsResult;

    @wire(getProjects)
    wiredProjects(result) {
        this.wiredProjectsResult = result;

        if (result.data) {
            this.projects = result.data;
            this.error = undefined;
            this.isLoading = false;
        } else if (result.error) {
            this.error = result.error;
            this.projects = [];
            this.isLoading = false;
        }
    }

    refreshProjects() {
        if (!this.wiredProjectsResult) {
            return;
        }

        this.isLoading = true;

        refreshApex(this.wiredProjectsResult)
            .then(() => {
                this.error = undefined;
            })
            .catch((err) => {
                this.error = err;
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    handleSearch(event) {
        this.searchTerm = (event.target.value || '').toLowerCase().trim();
    }

    handleStatusChange(event) {
        this.selectedStatus = event.detail.value;
    }

    get displayedProjects() {
        return this.projects.filter((project) => {
            var projectName = project.Name || '';

            var matchesSearch =
                projectName.toLowerCase().includes(this.searchTerm);

            var matchesStatus =
                this.selectedStatus === 'All' ||
                project.Project_Status__c === this.selectedStatus;

            return matchesSearch && matchesStatus;
        });
    }

    get totalProjects() {
        return this.projects.length;
    }

    get approvedProjects() {
        return this.projects.filter(
            (project) => project.Project_Status__c === 'Approved'
        ).length;
    }

    get pendingProjects() {
        return this.projects.filter(
            (project) =>
                project.Project_Status__c === 'Draft' ||
                project.Project_Status__c === 'Submitted' ||
                project.Project_Status__c === 'Pending'
        ).length;
    }

    get rejectedProjects() {
        return this.projects.filter(
            (project) => project.Project_Status__c === 'Rejected'
        ).length;
    }

    get hasProjects() {
        return this.displayedProjects.length > 0;
    }

    get errorMessage() {
        if (this.error && this.error.body && this.error.body.message) {
            return this.error.body.message;
        }

        return 'Unable to load projects.';
    }
}