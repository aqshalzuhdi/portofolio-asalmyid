export const useJobApplicationSectionTypeData = () => {
    const jobApplicationSectionTypeOptions = [
        { id: 'TEXT', text: 'TEXT (Default)' },
        { id: 'HEADING', text: 'HEADING (With styling)' },
        { id: 'CALLOUT', text: 'CALLOUT (Highlighted Box)' },
        { id: 'H_SCROLL', text: 'Card with Horizontal Scroll' },
        { id: 'V_SCROLL', text: 'Card with Vertical Scroll' }
    ];

    const jobApplicationSectionItemTypeOptions = [
        { id: 'PARAGRAPH', text: 'PARAGRAPH (Justify Style)' },
        { id: 'UNORDERED_LIST', text: 'UNORDERED_LIST (Bullet)' },
        { id: 'ORDERED_LIST', text: 'ORDERED_LIST (1.. 2.. 3..)' },
        { id: 'CHECKLIST', text: 'CHECKLIST (✅)' },
        { id: 'QUOTE', text: 'QUOTE (Quoted Text)' },
        { id: 'CALLOUT', text: 'CALLOUT (Highlighted Box)' },
        { id: 'BADGE', text: 'BADGE' },
        { id: 'BADGE_CHECK', text: 'BADGE with Check Icon' },
    ];

    return {
        jobApplicationSectionTypeOptions,
        jobApplicationSectionItemTypeOptions,
    }
}