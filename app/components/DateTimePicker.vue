<script setup>
import { ref, watch } from 'vue'
import { VueDatePicker } from '@vuepic/vue-datepicker'
import '@vuepic/vue-datepicker/dist/main.css'

const props = defineProps({
    modelValue: {
        type: [String, Date, null],
        default: null
    }
})

const emit = defineEmits(['update:modelValue'])

const selectedDate = ref(
    props.modelValue ? new Date(props.modelValue) : null
)

watch(() => props.modelValue, (value) => {
    selectedDate.value = value ? new Date(value) : null
})

const handleUpdate = (value) => {
    selectedDate.value = value
    emit('update:modelValue', value ? value.toISOString() : null)
}
</script>

<template>
    <ClientOnly>
        <VueDatePicker 
            :model-value="selectedDate"
            @update:model-value="handleUpdate"
            format="dd-MM-yyyy HH:mm"
            :enable-time-picker="true"
            time-picker-inline
            auto-apply
            :is-24="true" />
    </ClientOnly>
</template>