import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/usage_cost/chat_usage_feature.dart';

void main() {
  test('쓰임 → 기능 묶음', () {
    const expected = {
      ChatUsagePurpose.chat: ChatUsageFeature.chat,
      ChatUsagePurpose.chatSuggest: ChatUsageFeature.chat,
      ChatUsagePurpose.diaryDraft: ChatUsageFeature.diary,
      ChatUsagePurpose.storyClassify: ChatUsageFeature.diary,
      ChatUsagePurpose.aiFill: ChatUsageFeature.diary,
      ChatUsagePurpose.dayRecap: ChatUsageFeature.diary,
      ChatUsagePurpose.periodReview: ChatUsageFeature.diary,
      ChatUsagePurpose.wikiDistill: ChatUsageFeature.memory,
      ChatUsagePurpose.autoMemory: ChatUsageFeature.memory,
      ChatUsagePurpose.diaryMemory: ChatUsageFeature.memory,
      ChatUsagePurpose.tasteProfile: ChatUsageFeature.memory,
      ChatUsagePurpose.personaLearn: ChatUsageFeature.memory,
      ChatUsagePurpose.personaImport: ChatUsageFeature.memory,
      ChatUsagePurpose.speechRestore: ChatUsageFeature.chat,
      ChatUsagePurpose.imageGenerate: ChatUsageFeature.image,
      ChatUsagePurpose.translate: ChatUsageFeature.translate,
      ChatUsagePurpose.todoParse: ChatUsageFeature.other,
    };
    expect(expected.keys.toSet(), ChatUsagePurpose.values.toSet());
    for (final MapEntry(:key, :value) in expected.entries) {
      expect(ChatUsageFeature.of(key), value, reason: key.name);
    }
  });
}
