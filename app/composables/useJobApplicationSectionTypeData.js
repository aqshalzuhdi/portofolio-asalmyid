export const useJobApplicationSectionTypeData = () => {
    const jobApplicationSectionTypeOptions = [
        { id: 'TEXT', text: 'Standard Card (Default)' },
        { id: 'HEADING', text: 'Featured Card (Bold Title)' },
        { id: 'CALLOUT', text: 'Callout Card (Highlighted Box)' },
        { id: 'H_SCROLL', text: 'Horizontal Scroll (Swipeable Row)' },
    ];

    const jobApplicationSectionItemTypeOptions = [
        { id: 'PARAGRAPH', text: 'Paragraph (Justified Text)' },
        { id: 'UNORDERED_LIST', text: 'Bullet List (•)' },
        { id: 'ORDERED_LIST', text: 'Numbered List (1, 2, 3)' },
        { id: 'CHECKLIST', text: 'Checklist (✓)' },
        { id: 'QUOTE', text: 'Quote (Italic Block)' },
        { id: 'CALLOUT', text: 'Callout (Info Box)' },
        { id: 'BADGE', text: 'Badge / Tag' },
        { id: 'BADGE_CHECK', text: 'Badge with Check Icon (✓)' },
    ];

    return {
        jobApplicationSectionTypeOptions,
        jobApplicationSectionItemTypeOptions,
    }
}