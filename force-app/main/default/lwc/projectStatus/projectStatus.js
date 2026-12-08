import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getProjects from '@salesforce/apex/OnboardingProjectController.getProjects';
import updateProjectStatus from '@salesforce/apex/OnboardingProjectStatusController.updateProjectStatus';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const COLUMNS = [
    { label: 'Project Number', fieldName: 'Name', type: 'text' },
    { label: 'Current Status', fieldName: 'Project_Status__c', type: 'text' },
    { label: 'Priority', fieldName: 'Priority__c', type: 'text' },
    { label: 'Risk Level', fieldName: 'Risk_Level__c', type: 'text' }
];

export default class ProjectStatus extends LightningElement {
    columns = COLUMNS;
    projects = [];
    selectedProjectId;
    newStatus = '';
    wiredProjectsResult;
    error;
    isLoading = true;

    statusOptions = [
        { label: 'Draft', value: 'Draft' },
        { label: 'Initiated', value: 'Initiated' },
        { label: 'Documents Pending', value: 'Documents Pending' },
        { label: 'Under Review', value: 'Under Review' },
        { label: 'Approved', value: 'Approved' },
        { label: 'Completed', value: 'Completed' },
        { label: 'On Hold', value: 'On Hold' },
        { label: 'Cancelled', value: 'Cancelled' },
        { label: 'Rejected', value: 'Rejected' }
    ];

    @wire(getProjects)
    wiredProjects(result) {
        this.wiredProjectsResult = result;

        if (result.data) {
            this.projects = result.data;
            this.error = undefined;
            this.isLoading = false;
        } else if (result.error) {
            this.projects = [];
            this.error = result.error.body?.message ||
                'Unable to load projects.';
            this.isLoading = false;
        }
    }

    handleRowSelection(event) {
        const selectedRows = event.detail.selectedRows;
        this.selectedProjectId =
            selectedRows.length > 0 ? selectedRows[0].Id : undefined;
    }

    handleStatusChange(event) {
        this.newStatus = event.detail.value;
    }

    get isUpdateDisabled() {
        return !this.selectedProjectId || !this.newStatus;
    }

    async handleUpdate() {
        if (this.isUpdateDisabled) {
            return;
        }

        this.isLoading = true;

        try {
            await updateProjectStatus({
                projectId: this.selectedProjectId,
                newStatus: this.newStatus
            });

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Project status updated successfully.',
                    variant: 'success'
                })
            );

            this.selectedProjectId = undefined;
            this.newStatus = '';

            await refreshApex(this.wiredProjectsResult);

        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error.body?.message ||
                        error.message ||
                        'Unable to update project status.',
                    variant: 'error'
                })
            );
        } finally {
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