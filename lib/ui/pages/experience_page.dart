part of 'page.dart';

class ExperiencePage extends StatefulWidget {
  const new({super.key});

  @override
  State<ExperiencePage> createState() => _ExperiencePageState();
}

class _ExperiencePageState extends State<ExperiencePage> {
  @override
  Widget build(BuildContext context) {
    return InitialPage(
      title: Text(
        'Experience',
        style: textStyle.copyWith(fontSize: 16, fontWeight: bold),
      ),
      centerTitle: true,
      appBarActions: [Icon(Icons.add)],
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: kWhiteColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: kBlackColor.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.network(
                        'https://backoffice.asal.my.id/images/brands/slack.png',
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 32,
                            height: 32,
                            color: kGreyColor.withValues(alpha: 0.1),
                            child: Icon(
                              Icons.business,
                              size: 16,
                              color: kGreyColor,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Company Name PT ABCDABCDABCDABCDABCD',
                          style: textStyle.copyWith(
                            fontSize: 16,
                            fontWeight: extraBold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Position in this Company',
                          style: textStyle.copyWith(
                            fontSize: 12,
                            fontWeight: semiBold,
                            color: kPrimaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  InkWell(
                    onTap: () {},
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: kGreyColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Icon(Icons.edit, color: kGreyColor, size: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  _JobExperienceBadgeWidget(text: 'Jan 2024 - Jul 2026'),
                  _JobExperienceBadgeWidget(
                    text: 'Cikarang, West Java / On-site',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('DETAILS', style: textStyle.copyWith(fontSize: 24)),
              const SizedBox(height: 14),
              Text(
                'SKILL STACKS',
                style: textStyle.copyWith(
                  fontSize: 10,
                  color: kBlackColor,
                  fontWeight: bold,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  _JobExperienceBadgeWidget(text: 'Laravel'),
                  _JobExperienceBadgeWidget(text: 'Codeigniter'),
                  _JobExperienceBadgeWidget(text: 'Codeigniter'),
                  _JobExperienceBadgeWidget(text: 'Codeigniter'),
                  _JobExperienceBadgeWidget(text: 'Codeigniter'),
                  _JobExperienceBadgeWidget(text: 'Codeigniter'),
                  _JobExperienceBadgeWidget(text: 'Codeigniter'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _JobExperienceBadgeWidget extends StatelessWidget {
  final String text;
  const _JobExperienceBadgeWidget({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}
