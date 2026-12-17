import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// 국내 광고 동의창.
/// 1: 국외 이전 + 맞춤형 광고 동의
/// 2: 국외 이전만 동의(맞춤형이 아닌 광고)
/// 3: 동의하지 않음(광고를 요청하지 않음)
Future<int> showKrAdConsent(BuildContext context) async {
  final previous = FFAppState().adConsentKr;
  final theme = FlutterFlowTheme.of(context);

  Widget item(String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(
                text: '$label: ',
                style: theme.bodySmall.copyWith(fontWeight: FontWeight.w600)),
            TextSpan(text: value, style: theme.bodySmall),
          ]),
        ),
      );

  Widget choice(BuildContext dialogContext, String text, int value) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(value),
            style: FilledButton.styleFrom(
              textStyle: theme.labelLarge,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            ),
            child: Text(text, textAlign: TextAlign.center),
          ),
        ),
      );

  final result = await showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text('광고 및 개인정보 안내', style: theme.titleLarge),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '고양이 백과사전은 무료로 제공되며, 화면 하단에 Google AdMob 광고를 표시합니다. '
                '광고를 표시하려면 아래 정보가 국외로 이전됩니다. '
                '동의는 선택이며, 동의하지 않아도 앱의 모든 기능을 그대로 이용할 수 있습니다.',
                style: theme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text('[선택] 개인정보 국외 이전 동의', style: theme.labelLarge),
              item('이전받는 자', 'Google LLC (문의: support.google.com/policies)'),
              item('이전 국가', '미국 등 Google 데이터센터가 있는 국가'),
              item('이전 항목',
                  '광고 ID·앱 세트 ID 등 기기 식별자, IP 주소(대략적 위치 추정에 쓰일 수 있음), 기기·운영체제 정보, 광고 조회·탭 기록, 진단 정보'),
              item('이전 시기와 방법', '동의 후 광고를 요청하거나 표시할 때 암호화된 네트워크로 전송'),
              item('이용 목적', '광고 표시, 광고 성과 측정, 부정 클릭 방지'),
              item('보유·이용 기간', 'Google 개인정보처리방침에서 정한 기간'),
              item('거부 방법과 효과',
                  '아래에서 \'동의하지 않음\'을 고르면 광고를 요청하지 않고 정보도 전송하지 않습니다. 앱 기능에는 제한이 없습니다.'),
              const SizedBox(height: 10),
              Text('[선택] 맞춤형 광고 동의', style: theme.labelLarge),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '동의하면 Google이 위 정보를 관심사에 맞는 광고에도 이용합니다. '
                  '맞춤형 광고에 동의하지 않아도, 국외 이전에 동의했다면 맞춤형이 아닌 광고를 표시하며 '
                  '이때도 광고 ID와 접속 정보 등이 광고 표시·측정·부정 방지를 위해 처리됩니다.',
                  style: theme.bodySmall,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '선택은 설정 › 광고 설정에서 언제든 바꾸거나 철회할 수 있습니다.',
                style: theme.bodySmall,
              ),
              TextButton(
                onPressed: () => launchUrl(
                  Uri.parse('https://xldkswnl-oss.github.io/privacy/cat.html'),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text('개인정보처리방침 보기', style: theme.bodySmall),
              ),
            ],
          ),
        ),
        actions: [
          Builder(
            builder: (dialogContext) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                choice(dialogContext, '국외 이전과 맞춤형 광고에 모두 동의', 1),
                choice(dialogContext, '국외 이전만 동의 (맞춤형이 아닌 광고)', 2),
                choice(dialogContext, '동의하지 않음 (광고 없음)', 3),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  final consent = result ?? 3;
  FFAppState().adConsentKr = consent;

  if (consent == 3) {
    // 거부·철회: 광고 요청을 멈춘다(KrAdBanner는 1·2일 때만 광고를 요청).
    FFAppState().adsAllowed = false;
    FFAppState().adPrivacyOptionsRequired = false;
  } else if (previous != 0 && !FFAppState().adsAllowed) {
    // 설정에서 거부 → 동의로 바꾼 경우: 이때 처음으로 Google UMP 확인을 요청한다.
    // (첫 실행 때는 홈 화면이 동의창 다음에 gatherAdConsent를 호출한다.)
    FFAppState().adsAllowed = await gatherAdConsent();
  }
  FFAppState().update(() {});
  return consent;
}
