import 'package:mocktail/mocktail.dart';
import 'package:modak/core/media/modak_image_picker.dart';
import 'package:modak/data/auth/supabase_auth_gateway.dart';
import 'package:modak/data/chat/supabase_chat_gateway.dart';
import 'package:modak/data/event/supabase_event_gateway.dart';
import 'package:modak/data/group/supabase_group_gateway.dart';
import 'package:modak/data/profile/supabase_profile_gateway.dart';
import 'package:modak/data/safety/supabase_safety_gateway.dart';
import 'package:modak/domain/auth/repository/auth_repository.dart';
import 'package:modak/domain/auth/usecase/auth_use_case.dart';
import 'package:modak/domain/chat/usecase/chat_use_case.dart';
import 'package:modak/domain/event/usecase/event_use_case.dart';
import 'package:modak/domain/group/usecase/group_use_case.dart';
import 'package:modak/domain/safety/usecase/safety_use_case.dart';
import 'package:modak/domain/chat/repository/chat_repository.dart';
import 'package:modak/domain/event/repository/event_repository.dart';
import 'package:modak/domain/group/repository/group_repository.dart';
import 'package:modak/domain/profile/repository/profile_repository.dart';
import 'package:modak/domain/safety/repository/safety_repository.dart';

class MockAuthGateway extends Mock implements SupabaseAuthGateway {}

class MockProfileGateway extends Mock implements SupabaseProfileGateway {}

class MockGroupGateway extends Mock implements SupabaseGroupGateway {}

class MockChatGateway extends Mock implements SupabaseChatGateway {}

class MockEventGateway extends Mock implements SupabaseEventGateway {}

class MockSafetyGateway extends Mock implements SupabaseSafetyGateway {}

class MockAuthRepository extends Mock implements AuthRepository {}

class MockProfileRepository extends Mock implements ProfileRepository {}

class MockGroupRepository extends Mock implements GroupRepository {}

class MockChatRepository extends Mock implements ChatRepository {}

class MockEventRepository extends Mock implements EventRepository {}

class MockSafetyRepository extends Mock implements SafetyRepository {}

// 화면 시험용 UseCase 파사드 대역.

class MockAuthUseCase extends Mock implements AuthUseCase {}

class MockGroupUseCase extends Mock implements GroupUseCase {}

class MockChatUseCase extends Mock implements ChatUseCase {}

class MockEventUseCase extends Mock implements EventUseCase {}

class MockSafetyUseCase extends Mock implements SafetyUseCase {}

/// 앨범 고르기 대역.
class MockImagePicker extends Mock implements ModakImagePicker {}
