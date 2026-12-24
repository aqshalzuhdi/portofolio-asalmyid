export type CareerOpsModule = 'application_kit' | 'tailored_cv' | 'cover_letter'

export type CareerOpsIncludeFlags = {
    cvIngest: boolean
    tailoredCv: boolean
    coverLetter: boolean
    jobEvaluation: boolean
    formAnswers: boolean
    applyPrefill: boolean
    cvStudioRewrite: boolean
}

export type CareerOpsModuleOverride = {
    generatePdf?: boolean
    template?: string
    format?: 'a4' | 'letter'
    tone?: string
    language?: string
    presetId?: string
    promptId?: string
}

export type CareerOpsGeneratePayload = {
    language: string
    generate_pdf: boolean
    async?: boolean
    model: string
    template: string
    format?: 'a4' | 'letter'
    tone?: string
    maxPages?: number | ''
    aiProvider?: string
    presetId?: string
    promptId?: string
    include?: CareerOpsIncludeFlags
    tailoredCv?: CareerOpsModuleOverride
    coverLetter?: CareerOpsModuleOverride
    cvIngest?: { language: string }
    jobEvaluation?: { language: string }
    formAnswers?: { language: string }
    applyPrefill?: { language: string }
    cvStudioRewrite?: { language: string }
    formQuestions?: string[]
    company?: string
    role?: string
}

export type CareerOpsListParams = {
    job_application_id?: number | string
    module?: CareerOpsModule | ''
    status?: string
    search?: string
    page?: number
    per_page?: number
    sort?: string
}

export type CareerOpsAnswer = {
    question: string
    answer: string
    needsConfirmation?: boolean
}

export type CareerOpsRecord = {
    id: number
    job_application_id: number
    request_id?: string
    module?: string
    is_async?: boolean | null
    generate_pdf?: boolean | null
    username?: string
    status?: string
    reference_format?: string
    model?: string
    model_scope?: string
    company?: string
    role?: string
    fit_summary?: string
    match_score?: number | string | null
    gaps?: string[] | string | null
    answers?: CareerOpsAnswer[] | string | null
    outreach?: Record<string, unknown> | string | null
    cv_payload?: Record<string, unknown> | string | null
    tailored_cv_markdown?: string
    cover_letter?: string
    cv_pdf_file_name?: string
    cv_pdf_file_id?: string
    cv_pdf_url?: string
    cover_letter_pdf_file_name?: string
    cover_letter_pdf_file_id?: string
    cover_letter_pdf_url?: string
    error_message?: string
    pdf_errors?: string[] | string | null
    generated_at?: string
    deleted_at?: string | null
    created_at?: string
    updated_at?: string
}

export const CAREER_OPS_DEFAULT_INCLUDE: CareerOpsIncludeFlags = {
    cvIngest: true,
    tailoredCv: true,
    coverLetter: true,
    jobEvaluation: false,
    formAnswers: false,
    applyPrefill: false,
    cvStudioRewrite: false
}

export const CAREER_OPS_DEFAULTS: CareerOpsGeneratePayload = {
    language: 'en',
    generate_pdf: true,
    async: true,
    model: '',
    template: '',
    format: 'a4',
    tone: '',
    maxPages: '',
    aiProvider: '',
    presetId: '',
    promptId: ''
}

export function buildCareerOpsRequestBody(
    mode: CareerOpsModule,
    input: CareerOpsGeneratePayload
): Record<string, unknown> {
    const cleanModel = typeof input.model === 'string' ? input.model.trim() : ''
    const cleanTemplate = typeof input.template === 'string' ? input.template.trim() : ''
    const cleanTone = typeof input.tone === 'string' ? input.tone.trim() : ''
    const cleanAiProvider = typeof input.aiProvider === 'string' ? input.aiProvider.trim() : ''
    const cleanPresetId = typeof input.presetId === 'string' ? input.presetId.trim() : ''
    const cleanPromptId = typeof input.promptId === 'string' ? input.promptId.trim() : ''

    const body: Record<string, unknown> = {
        language: (input.language || 'en').trim() || 'en',
        generate_pdf: Boolean(input.generate_pdf),
        model: cleanModel,
        template: cleanTemplate,
        format: input.format === 'letter' ? 'letter' : 'a4'
    }

    if (mode !== 'application_kit') {
        body.async = input.async !== false
    }

    if (cleanAiProvider) {
        body.aiProvider = cleanAiProvider
    }
    if (cleanPresetId) {
        body.presetId = cleanPresetId
    }
    if (cleanPromptId) {
        body.promptId = cleanPromptId
    }

    if (mode === 'application_kit') {
        const defaultLang = String(body.language || 'en')
        body.include = input.include
            ? { ...input.include, applyPrefill: false, cvStudioRewrite: false }
            : { ...CAREER_OPS_DEFAULT_INCLUDE, applyPrefill: false, cvStudioRewrite: false }
        if (cleanTone) {
            body.tone = cleanTone
        }
        if (input.company !== undefined) body.company = String(input.company || '').trim()
        if (input.role !== undefined) body.role = String(input.role || '').trim()
        if (Array.isArray(input.formQuestions) && input.formQuestions.length > 0) {
            body.formQuestions = input.formQuestions.map((q) => String(q || '').trim()).filter(Boolean)
        }
        body.tailoredCv = {
            ...(input.tailoredCv || {}),
            language: (input.tailoredCv?.language || defaultLang).trim() || defaultLang
        }
        body.coverLetter = {
            ...(input.coverLetter || {}),
            language: (input.coverLetter?.language || defaultLang).trim() || defaultLang
        }
        body.cvIngest = { language: (input.cvIngest?.language || defaultLang).trim() || defaultLang }
        body.jobEvaluation = { language: (input.jobEvaluation?.language || defaultLang).trim() || defaultLang }
        body.formAnswers = { language: (input.formAnswers?.language || defaultLang).trim() || defaultLang }
        body.applyPrefill = { language: (input.applyPrefill?.language || defaultLang).trim() || defaultLang }
        body.cvStudioRewrite = { language: (input.cvStudioRewrite?.language || defaultLang).trim() || defaultLang }
    }

    if (mode === 'tailored_cv' && input.maxPages !== '' && input.maxPages !== undefined) {
        const parsed = Number(input.maxPages)
        if (Number.isInteger(parsed) && parsed >= 1 && parsed <= 20) {
            body.maxPages = parsed
        }
    }

    return body
}

export const useCareerOps = () => {
    const apiFetch = useApiFetch()

    const listRecords = (params: CareerOpsListParams = {}) => {
        const query: Record<string, string | number> = {
            draw: 1,
            page: params.page || 1,
            per_page: params.per_page || 10,
            sort: params.sort || '-id'
        }

        if (params.job_application_id !== undefined && params.job_application_id !== '') {
            query.job_application_id = params.job_application_id
        }
        if (params.module) {
            query.module = params.module
        }
        if (params.status) {
            query['filter[status]'] = params.status
        }
        if (params.search && params.search.trim()) {
            query.search = params.search.trim()
        }

        return apiFetch('/job-application/tailored-cv', {
            method: 'GET',
            query
        })
    }

    const getRecord = (id: number | string) => {
        return apiFetch(`/job-application/tailored-cv/${id}`, {
            method: 'GET'
        })
    }

    const generateApplicationKit = (
        jobApplicationId: number | string,
        payload: CareerOpsGeneratePayload
    ) => {
        return apiFetch(`/job-application/${jobApplicationId}/application-kit`, {
            method: 'POST',
            body: buildCareerOpsRequestBody('application_kit', payload)
        })
    }

    const generateTailoredCv = (
        jobApplicationId: number | string,
        payload: CareerOpsGeneratePayload
    ) => {
        return apiFetch(`/job-application/${jobApplicationId}/tailored-cv`, {
            method: 'POST',
            body: buildCareerOpsRequestBody('tailored_cv', payload)
        })
    }

    const generateCoverLetter = (
        jobApplicationId: number | string,
        payload: CareerOpsGeneratePayload
    ) => {
        return apiFetch(`/job-application/${jobApplicationId}/cover-letter`, {
            method: 'POST',
            body: buildCareerOpsRequestBody('cover_letter', payload)
        })
    }

    const deleteRecord = (id: number | string) => {
        return apiFetch(`/job-application/tailored-cv/${id}`, {
            method: 'POST',
            body: { action: 'delete' }
        })
    }

    const restoreRecord = (id: number | string) => {
        return apiFetch(`/job-application/tailored-cv/${id}/restore`, {
            method: 'POST',
            body: {}
        })
    }

    const forceDeleteRecord = (id: number | string) => {
        return apiFetch(`/job-application/tailored-cv/${id}/force-delete`, {
            method: 'POST',
            body: {}
        })
    }

    return {
        listRecords,
        getRecord,
        generateApplicationKit,
        generateTailoredCv,
        generateCoverLetter,
        deleteRecord,
        restoreRecord,
        forceDeleteRecord
    }
}
