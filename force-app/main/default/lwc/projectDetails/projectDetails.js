import { LightningElement, api, wire } from 'lwc';
import getProjectDetails from '@salesforce/apex/OnboardingProjectDetailsController.getProjectDetails';

export default class ProjectDetails extends LightningElement {
    @api recordId;

    project;
    error;
    isLoading = true;

    @wire(getProjectDetails, { projectId: '$recordId' })
    wiredProject({ data, error }) {
        this.isLoading = false;

        if (data) {
            this.project = data;
            this.error = undefined;
        } else if (error) {
            this.project = undefined;
            this.error = error;
        }
    }

    get hasProject() {
        return !!this.project;
    }

    get errorMessage() {
        return this.error?.body?.message || 'Unable to load project details.';
    }
}