part of 'page.dart';

class JobApplicationActivityPage extends StatefulWidget {
  const new({super.key});

  @override
  State<JobApplicationActivityPage> createState() =>
      _JobApplicationActivityPageState();
}

class _JobApplicationActivityPageState
    extends State<JobApplicationActivityPage> {
  @override
  Widget build(BuildContext context) {
    return InitialPage(
      title: Text(
        'Job Application Activity',
        style: textStyle.copyWith(fontSize: 16, fontWeight: bold),
      ),
      centerTitle: true,
      appBarActions: [
        IconButton(
          icon: Icon(Icons.edit_note, color: kBlackColor, size: 28),
          onPressed: () {},
        ),
      ],
      children: [
        _JobActivityCompanyWidget(),
        const SizedBox(height: 14),
        _JobApplicationAttachmentFileWidget(),
        const SizedBox(height: 14),
        _JobActivityRecruitmentPipelineWidget(),
        const SizedBox(height: 14),
        _JobActivityDescriptionWidget(),
      ],
    );
  }
}

class _JobActivityCompanyWidget extends StatelessWidget {
  const _JobActivityCompanyWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        boxShadow: [BoxShadow()],
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                padding: EdgeInsets.all(10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  // color: kPrimaryColor,
                ),
                child: Image.network(
                  'https://backoffice.asal.my.id/images/brands/slack.png',
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'AI Engineer',
                    style: textStyle.copyWith(
                      fontWeight: extraBold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Putra Boga Group',
                    style: textStyle.copyWith(
                      color: kBlackColor,
                      fontSize: 12,
                      fontWeight: regular,
                    ),
                  ),
                  Text(
                    'Penyetan Cok • D\'Cost Affiliate • Retail F&B',
                    style: textStyle.copyWith(
                      color: kGreyColor,
                      fontSize: 8,
                      fontWeight: bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: GridView(
              shrinkWrap: true,
              padding: EdgeInsets.only(top: 18),
              physics: const NeverScrollableScrollPhysics(), // Wajib agar tidak error saat digabung dengan CustomScrollView
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // Mengubah menjadi 2 kolom
                crossAxisSpacing: 12, // Jarak horizontal antar card
                mainAxisSpacing: 4, // Jarak vertikal antar card
                childAspectRatio: 1.8, // Mengatur rasio tinggi/lebar card. Sesuaikan (misal 1.0 atau 0.8) jika card terlalu tinggi/pendek
              ),
              children: [
                _JobActivityCompanyCardWidget(
                  icon: Icons.money_outlined,
                  iconColor: kPrimaryColor,
                  title: 'Salary',
                  value: 'Rp10.000.000',
                  subValue: 'Negotiable',
                ),
                _JobActivityCompanyCardWidget(
                  icon: Icons.map_outlined,
                  iconColor: Colors.lightBlue,
                  title: 'Location',
                  value: 'Surabaya, East Java',
                  subValue: 'On-site • Remote',
                ),
                _JobActivityCompanyCardWidget(
                  icon: Icons.work,
                  iconColor: Colors.green,
                  title: 'Type',
                  value: 'Full-time',
                  subValue: 'Permanent',
                ),
                _JobActivityCompanyCardWidget(
                  icon: Icons.send,
                  iconColor: Colors.pink,
                  title: 'Applied',
                  value: '09 Nov 2026',
                  subValue: 'CV Auto-generate',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JobActivityCompanyCardWidget extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final String value;
  final String? subValue;

  const _JobActivityCompanyCardWidget({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.value,
    this.subValue,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      // mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            // mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: textStyle.copyWith(
                  fontSize: 14,
                  fontWeight: regular,
                  color: kGreyColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                value,
                style: textStyle.copyWith(
                  fontWeight: bold,
                  fontSize: 14,
                  color: kBlackColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subValue!,
                style: textStyle.copyWith(
                  fontSize: 12,
                  fontWeight: medium,
                  color: Colors.green,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _JobApplicationAttachmentFileWidget extends StatelessWidget {
  const _JobApplicationAttachmentFileWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: kWhiteColor,
      ),
      child: Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kGreyColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(Icons.file_copy, color: Colors.red, size: 14),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CV_PT-LOREM-IPSUM-2AFG.pdfCV_PT-LOREM-IPSUM-2AFG.pdfCV_PT-LOREM-IPSUM-2AFG.pdfCV_PT-LOREM-IPSUM-2AFG.pdf',
                          style: textStyle.copyWith(
                            fontSize: 12,
                            fontWeight: bold,
                            color: kBlackColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Save in Google Drive',
                          style: textStyle.copyWith(
                            fontSize: 10,
                            fontWeight: regular,
                            color: kGreyColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: () {},
              child: Icon(Icons.download, color: Colors.blue, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}

class _JobActivityRecruitmentPipelineWidget extends StatelessWidget {
  const _JobActivityRecruitmentPipelineWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recruitment Pipeline',
                    style: textStyle.copyWith(fontSize: 16, fontWeight: bold),
                  ),
                  Text(
                    'Latest status recruitment pipeline',
                    style: textStyle.copyWith(
                      fontSize: 10,
                      fontWeight: regular,
                      color: kGreyColor,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () {},
                child: Row(
                  children: [
                    Icon(Icons.add, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Add',
                      style: textStyle.copyWith(
                        fontSize: 14,
                        fontWeight: regular,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _JobApplicationActivityPipelineDetailWidget(
            icon: Icons.check,
            iconColor: Colors.green,
            title: 'Applied',
            date: '09 Nov 2026, 17.45 WIB',
            description: '',
            isNextData: true,
          ),
          _JobApplicationActivityPipelineDetailWidget(
            icon: Icons.remove_red_eye,
            iconColor: kGreyColor,
            title: 'Shortlist',
            date: '10 Nov 2026, 13.45 WIB',
            description: 'HR was view your CV',
            isNextData: false,
          ),
        ],
      ),
    );
  }
}

class _JobApplicationActivityPipelineDetailWidget extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String date;
  final String? description;
  final bool isNextData;

  const _JobApplicationActivityPipelineDetailWidget({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.date,
    this.description,
    this.isNextData = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: iconColor.withValues(alpha: 0.2),
                  ),
                  child: Icon(icon, size: 16, color: iconColor),
                ),
                if (isNextData) const SizedBox(height: 4),
                if (isNextData)
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 2,
                        color: kGreyColor.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                if (isNextData) const SizedBox(height: 6),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textStyle.copyWith(
                    fontSize: 14,
                    fontWeight: bold,
                    color: kBlackColor,
                  ),
                ),
                Text(
                  date,
                  style: textStyle.copyWith(
                    fontSize: 10,
                    fontWeight: regular,
                    color: kGreyColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  description!,
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: regular,
                    color: kBlackColor,
                  ),
                ),
                if (description != '') const SizedBox(height: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JobActivityDescriptionWidget extends StatelessWidget {
  const _JobActivityDescriptionWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: kWhiteColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: textStyle.copyWith(
              fontSize: 16,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Lorem ipsum dolor sit amet Lorem ipsum dolor sit amet Lorem ipsum dolor sit amet',
            textAlign: TextAlign.justify,
            style: textStyle.copyWith(
              fontSize: 12,
              fontWeight: regular,
              color: kGreyColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Requirement & Job Description',
            style: textStyle.copyWith(
              fontSize: 14,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              _JobApplicationRequirementWidget(text: 'Hello World!'),
              _JobApplicationRequirementWidget(text: 'YOLOv8, Python, PyTorch'),
              _JobApplicationRequirementWidget(text: 'Bekerja sama'),
              _JobApplicationRequirementWidget(
                text: 'Lorem ipsum dolor sit amet, Lorem ipsum dolor sit amet, Lorem ipsum dolor sit amet',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JobApplicationRequirementWidget extends StatelessWidget {
  final String text;
  const _JobApplicationRequirementWidget({required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          // mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 8, color: Colors.green),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.justify,
                style: textStyle.copyWith(
                  fontSize: 10,
                  fontWeight: medium,
                  color: Colors.green,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
