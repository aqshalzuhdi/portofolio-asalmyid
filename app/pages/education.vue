<script setup>
definePageMeta({
	middleware: ['auth']
})

import { ref, onMounted, onBeforeUnmount, nextTick } from 'vue'
import Swal from 'sweetalert2'

const apiFetch = useApiFetch();
const { touchSession, clearSessionAndRedirect } = useAuth();

const tableRef = ref(null)
let dataTableInstance = null
let dtInterval = null

const degreeOptions = ref([
	{id: 'S3', text: 'S3'},
	{id: 'S2', text: 'S2'},
	{id: 'D4', text: 'D4'},
	{id: 'S1', text: 'S1'},
	{id: 'SMK', text: 'SMK'},
	{id: 'SMA', text: 'SMA'},
	{id: 'SMP', text: 'SMP'},
	{id: 'SD', text: 'SD'},
]);

const config = useRuntimeConfig()

const educationModalTitle = ref("Create Education");
const educationModalAction = ref("create");

const form = ref({
	id: '',
	institution: '',
	degree: '',
	major: '',
	location: '',
	start_date: '',
	end_date: '',
	gpa: '',
	description: ''
});

const initTable = async () => {
	await nextTick()

	// 1. Hancurkan instance lama dulu kalau ada, supaya gak numpuk/bug
	if ($.fn.DataTable.isDataTable(tableRef.value)) {
		$(tableRef.value).off('click', '.btn-edit')
        $(tableRef.value).off('click', '.btn-delete')

        // Jangan gunakan destroy(true)
        $(tableRef.value).off('.dt-custom');
        $(tableRef.value).DataTable().destroy()
	}

	// 2. Buat instance baru
	dataTableInstance = $(tableRef.value).DataTable({
		responsive: true,
		pageLength: 10,
		// destroy: true,
		serverSide: true,
		processing: true,

		// 2. Tarik data langsung lewat AJAX DataTables (otomatis muncul loading saat fetch)
		ajax: {
			url: `/api/education`,
			type: 'GET',
			cache: true,
			// headers: {
			//     'Authorization': `Bearer ${localStorage.getItem('token')}` 
			// },
			data: function (d) {
                const currentOrder = d.order?.[0];

                let sort = '-id';

                if (currentOrder) {
                    const orderedColumn = d.columns[currentOrder.column];

                    if (orderedColumn && orderedColumn.orderable !== false) {
                        const columnName = orderedColumn.name || orderedColumn.data;

                        if (typeof columnName === 'string' && columnName !== '') {
                            sort = currentOrder.dir === 'asc'
                                ? columnName
                                : `-${columnName}`;
                        }
                    }
                }

                return {
                    draw: d.draw,
                    page: Math.floor(d.start / d.length) + 1,
                    per_page: d.length,
                    search: d.search.value,
                    sort: sort,
                    columns: d.columns.map(column => ({
                        data: column.data,
                        name: column.name,
                        searchable: column.searchable,
                        orderable: column.orderable,
                        search: {
                            value: column.search.value
                        }
                    }))
                };
            },
			dataSrc: function (json) {
                // json.recordsTotal = json.meta?.total ?? 0;
                // json.recordsFiltered = json.meta?.total ?? 0;

				touchSession();
                return json.data || [];
            },
			error: function (xhr, error, code) {
				if(xhr.status == 401) {
					clearSessionAndRedirect();
					return;
				}

				console.error('Gagal memuat DataTables AJAX:', error, code, xhr.responseText);
			}
		},

		// 3. Petakan kolom sesuai key JSON API
		columns: [
			{
				data: null, // Tidak terikat ke field 'id' database
                searchable: false,
                orderable: false,
				className: 'text-center',
				render: function (data, type, row, meta) {
					return meta.row + meta.settings._iDisplayStart + 1;
				}
			},
			{
				data: 'institution',
				name: 'institution',
                searchable: true,
                orderable: true,
                defaultContent: '-',
				render: (data, type, row) => (!data) ? '-' : data,				
			},
			{
				data: 'degree',
                name: 'degree',
                searchable: true,
                orderable: true,
                defaultContent: '-',
				render: (data, type, row) => (!data) ? '-' : data,
			},
			{
				data: 'major',
                name: 'major',
                searchable: true,
                orderable: true,
                defaultContent: '-',
				render: (data, type, row) => (!data) ? '-' : data,
			},
			{
				data: 'location',
                name: 'location',
                searchable: true,
                orderable: true,
                defaultContent: '-',
				render: (data, type, row) => (!data) ? '-' : data,
			},
			{
				data: 'start_date',
                name: 'start_date',
                searchable: true,
                orderable: true,
                defaultContent: '-',
				render: (data, type, row) => (!data) ? '-' : data,
			},
			{
				data: 'end_date',
                name: 'end_date',
                searchable: true,
                orderable: true,
                defaultContent: '-',
				render: (data, type, row) => (!data) ? '-' : data,
			},
			{
				data: 'gpa',
                name: 'gpa',
                searchable: true,
                orderable: true,
                defaultContent: '-',
				render: (data, type, row) => (!data) ? '-' : data,
			},
			{
				data: 'description',
                name: 'description',
                searchable: true,
                orderable: true,
                defaultContent: '-',
				render: (data, type, row) => (!data) ? '-' : data,
			},
			{
				data: null,
				className: 'text-center align-middle',
				render: function (data, type, row) {
					let btn = `<button type="button" class="btn btn-sm btn-primary btn-edit me-1" data-id="${row.id}">
									<i class="mdi mdi-square-edit-outline"></i>
								</button>
								<button type="button" class="btn btn-sm btn-danger btn-delete" data-id="${row.id}">
									<i class="mdi mdi-trash-can-outline"></i>
								</button>`

					return btn;
				}
			}
		],
		dom:
			"<'row pt-3'<'col-sm-12 col-md-6'l><'col-sm-12 col-md-6'f>>" +
			"<'row'<'col-sm-12 table-responsive'tr>>" +
			"<'row pb-3'<'col-sm-12 col-md-5'i><'col-sm-12 col-md-7'p>>",
		language: {
			paginate: {
				previous: "<i class='mdi mdi-chevron-left'>",
				next: "<i class='mdi mdi-chevron-right'>"
			}
		},
		drawCallback: function () {
			$('.dataTables_paginate > .pagination').addClass('pagination-rounded')
		}
	})

	// Menangkap event klik pada tombol .btn-edit di dalam tabel
	$(tableRef.value).on('click', '.btn-edit', function () {
		const id = $(this).data('id')
		// Ambil data baris tersebut dari instance DataTables
		const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == id)

		if (rowData) {
			resetForm();

			// Masukkan data ke state form
			form.value = { ...rowData }

			educationModalAction.value = "update";
			educationModalTitle.value = "Edit Education";

			// Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
			const modalEl = document.getElementById('educationModal')
			const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
			modal.show()
		}
	})

	$(tableRef.value).on('click', '.btn-delete', function () {
		const id = $(this).data('id')
		handleDelete(id)
	})
}

onMounted(() => {
	// dtInterval = setInterval(() => {
	// 	if (window.$ && window.$.fn && window.$.fn.DataTable) {
	// 		clearInterval(dtInterval)

	// 		nextTick(() => {
	// 			
	// 		})
	// 	}
	// }, 100)

	initTable();
})

onBeforeUnmount(() => {
	// if (dtInterval) clearInterval(dtInterval)
	if (dataTableInstance) {
		$(tableRef.value).off('click', '.btn-edit')
		$(tableRef.value).off('click', '.btn-delete')
		dataTableInstance.destroy(true)
	}
})

const resetForm = () => {
	// Reset form
	form.value.institution = ''
	form.value.degree = ''
	form.value.major = ''
	form.value.location = ''
	form.value.start_date = ''
	form.value.end_date = ''
	form.value.gpa = ''
	form.value.description = ''
}

const createBtn = () => {
	educationModalAction.value = "create";
	educationModalTitle.value = "Create Education";

	resetForm();

	// Pastikan window.bootstrap ada sebelum menggunakannya
	if (typeof window !== 'undefined' && window.bootstrap) {
		const modalEl = document.getElementById('educationModal')
		if (modalEl) {
			const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
			modal.show()
		} else {
			console.error('Elemen modal tidak ditemukan di DOM.')
		}
	} else {
		console.error('Bootstrap JS belum ter-load.')
	}
}

const isLoading = ref(false);

const handleFormSubmit = async () => {
	isLoading.value = true

	try {
		const endpoint = educationModalAction.value === 'update' && form.value.id
			? `/education/${encodeURIComponent(String(form.value.id))}`
			: `/education`
		const response = await apiFetch(endpoint, {
			method: 'POST',
			body: {
				action: educationModalAction.value,
				data: form.value
			}
		})

		if (response && response.status) {
			console.log('Berhasil disimpan:', response)

			resetForm();

			// Optional: Tutup modal secara otomatis via JS Bootstrap setelah sukses
			const modalEl = document.getElementById('educationModal')
			const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
			if (modalInstance) modalInstance.hide()

			// 2. Reload data pada DataTable secara otomatis agar data terbaru muncul
			if (dataTableInstance) {
				dataTableInstance.ajax.reload(null, false) // false menjaga posisi pagination tetap di halaman saat ini
			}

			Swal.fire({
				icon: 'success',
				title: 'Berhasil!',
				text: 'Data saved successfully.',
				timer: 2000,
				showConfirmButton: false
			})
		}else{
			Swal.fire({
				icon: 'error',
				title: 'Error',
				text: response.message || 'Failed to fetch or execute the request.'
			})
		}
	} catch (error) {
		if(isUnauthorizedError(error)) return;

		Swal.fire({
			icon: 'error',
			title: 'Request Failed',
			text: error.message || 'Could not process your request. Please try again.'
		})
	} finally {
		isLoading.value = false
	}
}

const handleDelete = async (id) => {
	const result = await Swal.fire({
		title: 'Apakah kamu yakin?',
		text: "Data ini akan dihapus permanen!",
		icon: 'warning',
		showCancelButton: true,
		confirmButtonColor: '#d33',
		cancelButtonColor: '#6c757d',
		confirmButtonText: 'Ya, Hapus!',
		cancelButtonText: 'Batal',
		// 1. Aktifkan loader saat tombol konfirmasi ditekan
		showLoaderOnConfirm: true,
		// 2. Jalankan fungsi async di dalam preConfirm
		preConfirm: async () => {
			try {
				const payload = {
					action: 'delete',
					id: id
				}

				const response = await apiFetch(`/education/${encodeURIComponent(String(id))}`, {
					method: 'POST',
					body: payload
				})

				if (!response || !response.status) {
					// Lempar pesan error jika status API false/gagal
					// throw new Error(response?.message || 'Gagal menghapus data.')
					// throw Swal.fire('Gagal!', response.message || 'Gagal menghapus data.', 'error')
				}

				return response
			} catch (error) {
				if(isUnauthorizedError(error)) return null;

				Swal.showValidationMessage(error?.data?.message || error?.message || 'Could not complete the request. Please try again.')
			}
		},
		// Mencegah modal tertutup otomatis jika klik di luar
		allowOutsideClick: () => !Swal.isLoading()
	})

	// Jika proses preConfirm berhasil tanpa error
	if (result.isConfirmed) {
		// Reload DataTable agar baris yang dihapus hilang dari tabel
		if (dataTableInstance) {
			dataTableInstance.ajax.reload(null, false)
		}

		if (result.value.status) {
			Swal.fire({
				icon: 'success',
				title: 'Terhapus!',
				text: result.value?.message || 'Education record deleted successfully.',
				timer: 2000,
				showConfirmButton: false
			})
		} else {
			Swal.fire('Failed', result.value?.message || 'Could not delete the record. Please try again.', 'error')
		}

	}
}
</script>

<template>
	<div>
		<!-- Start Content-->
		<div class="container-fluid">
			<!-- start page title -->
			<div class="row">
				<div class="col-12">
					<div class="page-title-box">
						<div class="page-title-right">
							<button type="button" @click="createBtn" class="btn btn-sm btn-primary">
								<i class="mdi mdi-plus"></i>
							</button>
						</div>
						<h4 class="page-title">Education</h4>
					</div>
				</div>
			</div>
			<!-- end page title -->
			<div class="card">
				<div class="card-body py-0">
					<table ref="tableRef" class="table table-centered dt-responsive nowrap w-100">
						<thead class="table-light">
							<tr>
								<th>#</th>
								<th>Institution</th>
								<th>Degree</th>
								<th>Major</th>
								<th>Location</th>
								<th>Start Date</th>
								<th>End Date</th>
								<th>GPA</th>
								<th>Description</th>
								<th>Action</th>
							</tr>
						</thead>
						<tbody></tbody>
					</table>
				</div>
			</div>
		</div>

		<Modal modalId="educationModal" :modalTitle="educationModalTitle" formId="frmEducation" :isLoading="isLoading">
			<form id="frmEducation" @submit.prevent="handleFormSubmit">
				<div class="modal-body">
					<div class="mb-3">
						<label class="form-label">Institution</label>
						<input v-model="form.institution" type="text" class="form-control" />
					</div>
					<div class="mb-3">
						<label class="form-label">Degree</label>
						<Select2 
							v-model="form.degree"
							:options="degreeOptions"
							placeholder="Select degree"
							dropdownParent="#frmEducation"/>

						<!-- <input v-model="form.degree" type="text" class="form-control" required /> -->
					</div>
					<div class="mb-3">
						<label class="form-label">Major</label>
						<input v-model="form.major" type="text" class="form-control" />
					</div>
					<div class="mb-3">
						<label class="form-label">Location</label>
						<input v-model="form.location" type="text" class="form-control" />
					</div>
					<div class="mb-3">
						<label class="form-label">Start Date</label>
						<input v-model="form.start_date" type="text" class="form-control" />
					</div>
					<div class="mb-3">
						<label class="form-label">End Date</label>
						<input v-model="form.end_date" type="text" class="form-control" />
					</div>
					<div class="mb-3">
						<label class="form-label">Description</label>
						<input v-model="form.description" type="text" class="form-control" />
					</div>
				</div>
			</form>
		</Modal>
	</div>
</template>