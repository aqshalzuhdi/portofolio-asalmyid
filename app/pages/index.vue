<script setup>
const account = useCookie('account');

if (account && account != null) {
	// console.log(account.value.id);
}

definePageMeta({
	middleware: ['auth']
})
</script>

<template>
	<div>
		<!-- Start Content-->
		<div class="container-fluid">
			<!-- start page title -->
			<div class="row">
				<div class="col-12">
					<div class="page-title-box">
						<!-- <div class="page-title-right">
							<ol class="breadcrumb m-0">
								<li class="breadcrumb-item"><a href="javascript: void(0);">Hyper</a></li>
								<li class="breadcrumb-item"><a href="javascript: void(0);">Hyper</a></li>
								<li class="breadcrumb-item active">Dashboard</li>
							</ol>
						</div> -->
						<h4 class="page-title">Job Application Overview</h4>
					</div>
				</div>

				<!-- Job Application Overview -->
				<div class="col-12">
					<!-- <div class="card-header pb-2">
						<h4 class="header-title mb-1">Job Application Overview</h4>
						<p class="text-muted mb-0">Overview of your job application progress</p>
					</div> -->
					<!-- Total Applications -->
					<div class="row">
						<div class="col-md-3 col-sm-6">
							<div class="card">
								<div class="card-body p-0">
									<div class="border rounded p-3">
										<div class="d-flex justify-content-between align-items-center">
											<div>
												<p class="text-muted mb-1">Total</p>
												<h3 class="mb-0">16</h3>
											</div>
											<div class="avatar-sm">
												<span class="avatar-title bg-primary-subtle text-primary rounded">
													<i class="ri-briefcase-line fs-4"></i>
												</span>
											</div>
										</div>
									</div>
								</div>
							</div>
						</div>
						<div class="col-md-3 col-sm-6">
							<div class="card">
								<div class="card-body p-0">
									<div class="border rounded p-3">
										<div class="d-flex justify-content-between align-items-center">
											<div>
												<p class="text-muted mb-1">Interview</p>
												<h3 class="mb-0">4</h3>
											</div>
											<div class="avatar-sm">
												<span class="avatar-title bg-success-subtle text-success rounded">
													<i class="mdi mdi-calendar-check fs-4"></i>
												</span>
											</div>
										</div>
									</div>
								</div>
							</div>
						</div>
						<div class="col-md-3 col-sm-6">
							<div class="card">
								<div class="card-body p-0">
									<div class="border rounded p-3">
										<div class="d-flex justify-content-between align-items-center">
											<div>
												<p class="text-muted mb-1">Screening</p>
												<h3 class="mb-0">3</h3>
											</div>
											<div class="avatar-sm">
												<span class="avatar-title bg-warning-subtle text-warning rounded">
													<i class="mdi mdi-eye-outline fs-4"></i>
												</span>
											</div>
										</div>
									</div>
								</div>
							</div>
						</div>
						<div class="col-md-3 col-sm-6">
							<div class="card">
								<div class="card-body p-0">
									<div class="border rounded p-3">
										<div class="d-flex justify-content-between align-items-center">
											<div>
												<p class="text-muted mb-1">Rejected</p>
												<h3 class="mb-0">5</h3>
											</div>
											<div class="avatar-sm">
												<span class="avatar-title bg-danger-subtle text-danger rounded">
													<i class="ri-close-circle-line fs-4"></i>
												</span>
											</div>
										</div>
									</div>
								</div>
							</div>
						</div>
					</div>
				</div>

				<div class="col-12">
					<div class="card">
						<div class="card-header pb-2">
							<!-- <div class="pb-2"> -->
							<h4 class="header-title mb-1">Upcoming Activities</h4>
							<!-- <p class="text-muted mb-0">Monitor activity on your CV links</p> -->
							<!-- </div> -->
						</div>
						<div class="card-body mb-3 simplebar-scrollable-y" data-simplebar="init"
							style="max-height: 304px;">
							<div class="simplebar-wrapper" style="margin: 0px -24px;">
								<div class="simplebar-height-auto-observer-wrapper">
									<div class="simplebar-height-auto-observer"></div>
								</div>
								<div class="simplebar-mask">
									<div class="simplebar-offset" style="right: 0px; bottom: 0px;">
										<div class="simplebar-content-wrapper" tabindex="0" role="region"
											aria-label="scrollable content"
											style="height: auto; overflow: hidden scroll;">
											<div class="simplebar-content px-3">
												<div class="border rounded p-2 mb-2">
													<ul class="list-inline mb-2">
														<li class="list-inline-item font-16 fw-semibold"><a
																href="javascript:void(0);" class="text-reset">Landing
																Page Design</a></li>
														<li class="list-inline-item text-muted"><i
																class="mdi mdi-circle-small"></i></li>
														<li class="list-inline-item font-13 fw-semibold text-muted">2
															Hrs ago</li>
													</ul>
													<p class="text-muted mb-0">Create a new landing page (Saas Product)
													</p>
													<p class="text-muted mb-0"><i
															class="mdi mdi-account-group me-1"></i> <b>5</b> People</p>
												</div>
												<div class="border rounded p-2 mb-2">
													<ul class="list-inline mb-2">
														<li class="list-inline-item font-16 fw-semibold"><a
																href="javascript:void(0);" class="text-reset">Admin
																Dashboard</a></li>
														<li class="list-inline-item text-muted"><i
																class="mdi mdi-circle-small"></i></li>
														<li class="list-inline-item font-13 fw-semibold text-muted">3
															Hrs ago</li>
													</ul>
													<p class="text-muted mb-0">Create a new Admin dashboard</p>
													<p class="text-muted mb-0"><i
															class="mdi mdi-account-group me-1"></i> <b>2</b> People</p>
												</div>
												<div class="border rounded p-2 mb-2">
													<ul class="list-inline mb-2">
														<li class="list-inline-item font-16 fw-semibold"><a
																href="javascript:void(0);" class="text-reset">Client
																Work</a></li>
														<li class="list-inline-item text-muted"><i
																class="mdi mdi-circle-small"></i></li>
														<li class="list-inline-item font-13 fw-semibold text-muted">5
															Hrs ago</li>
													</ul>
													<p class="text-muted mb-0">Create a new Power Project (Sktech
														design)</p>
													<p class="text-muted mb-0"><i
															class="mdi mdi-account-group me-1"></i> <b>2</b> People</p>
												</div>
												<div class="border rounded p-2 mb-2">
													<ul class="list-inline mb-2">
														<li class="list-inline-item font-16 fw-semibold"><a
																href="javascript:void(0);" class="text-reset">UI/UX
																Design</a></li>
														<li class="list-inline-item text-muted"><i
																class="mdi mdi-circle-small"></i></li>
														<li class="list-inline-item font-13 fw-semibold text-muted">6
															Hrs ago</li>
													</ul>
													<p class="text-muted mb-0">Create a new UI Kit in figma</p>
													<p class="text-muted mb-0"><i
															class="mdi mdi-account-group me-1"></i> <b>3</b> People</p>
												</div>

												<div class="text-center">
													<i class="mdi mdi-dots-circle mdi-spin font-20 text-muted"></i>
												</div>
											</div>
										</div>
									</div>
								</div>
								<div class="simplebar-placeholder" style="width: 314px; height: 571px;"></div>
							</div>
							<div class="simplebar-track simplebar-horizontal" style="visibility: hidden;">
								<div class="simplebar-scrollbar" style="width: 0px; display: none;"></div>
							</div>
							<div class="simplebar-track simplebar-vertical" style="visibility: visible;">
								<div class="simplebar-scrollbar"
									style="height: 161px; transform: translate3d(0px, 0px, 0px); display: block;"></div>
							</div>
						</div>
					</div>
				</div>

				<!-- HR Engagement Monitoring -->
				<div class="col-12">
					<div class="pb-2">
						<h4 class="header-title mb-1">HR Engagement Monitoring</h4>
						<p class="text-muted mb-0">Monitor activity on your CV links</p>
					</div>
					<div class="card">
						<div class="card-body">
							<!-- Engagement Statistics -->
							<div class="row g-3">
								<!-- Total CV Views -->
								<div class="col-md-3 col-sm-6">
									<div class="border rounded p-3">
										<p class="text-muted mb-1">Total CV Views</p>
										<h3 class="mb-0">28</h3>
										<small class="text-muted">All-time visits</small>
									</div>
								</div>

								<!-- Unique Visitors -->
								<div class="col-md-3 col-sm-6">
									<div class="border rounded p-3">
										<p class="text-muted mb-1">Unique Visitors</p>
										<h3 class="mb-0">12</h3>
										<small class="text-muted">Based on access tracking</small>
									</div>
								</div>

								<!-- Active CV Links -->
								<div class="col-md-3 col-sm-6">
									<div class="border rounded p-3">
										<p class="text-muted mb-1">Active CV Links</p>
										<h3 class="mb-0">8</h3>
										<small class="text-muted">Currently active tokens</small>
									</div>
								</div>

								<!-- Last CV Access -->
								<div class="col-md-3 col-sm-6">
									<div class="border rounded p-3">
										<p class="text-muted mb-1">Last CV Access</p>
										<h5 class="mb-1">30 Oct 2026</h5>
										<small class="text-muted">10:45 AM</small>
									</div>
								</div>
							</div>

							<!-- Recent CV Access -->
							<div class="mt-3">
								<div class="d-flex justify-content-between align-items-center mb-3">
									<h5 class="mb-0">Recent CV Access</h5>
									<a href="#" class="text-primary">View All</a>
								</div>

								<div class="table-responsive">
									<table class="table table-centered table-hover mb-0">
										<thead class="table-light">
											<tr>
												<th>Company / Application</th>
												<th>Access Date</th>
												<th>IP Address</th>
												<th>CV Link</th>
												<th>Status</th>
											</tr>
										</thead>
										<tbody>
											<tr>
												<td>
													<h5 class="font-14 my-1">PT Example Indonesia</h5>
													<span class="text-muted font-13">Software Developer</span>
												</td>
												<td>30 Oct 2026, 10:45</td>
												<td>192.168.1.10</td>
												<td>CV - October 2026</td>
												<td>
													<span class="badge bg-success-subtle text-success">
														Accessed
													</span>
												</td>
											</tr>

											<tr>
												<td>
													<h5 class="font-14 my-1">PT Technology Indonesia</h5>
													<span class="text-muted font-13">Application
														Developer</span>
												</td>
												<td>29 Oct 2026, 14:20</td>
												<td>192.168.1.15</td>
												<td>CV - October 2026</td>
												<td>
													<span class="badge bg-success-subtle text-success">
														Accessed
													</span>
												</td>
											</tr>

											<tr>
												<td>
													<h5 class="font-14 my-1">PT Digital Solution</h5>
													<span class="text-muted font-13">Software Developer</span>
												</td>
												<td>28 Oct 2026, 09:15</td>
												<td>192.168.1.20</td>
												<td>CV - September 2026</td>
												<td>
													<span class="badge bg-success-subtle text-success">
														Accessed
													</span>
												</td>
											</tr>
										</tbody>
									</table>
								</div>
							</div>

							<div class="alert alert-info mt-3 mb-0" role="alert">
								<i class="ri-information-line me-1"></i>
								CV access indicates that the link was opened. It does not confirm
								that the visitor was an HR representative or read the entire CV.
							</div>
						</div>
					</div>
				</div>
			</div>
			<!-- end page title -->

		</div>
		<!-- container -->
	</div>
</template>