import '../core/api_client.dart';
import '../models/rewards_summary.dart';

abstract class RewardsService {
  Future<RewardsSummary> getSummary();
}

class HttpRewardsService implements RewardsService {
  HttpRewardsService(this._client);

  final ApiClient _client;

  @override
  Future<RewardsSummary> getSummary() async {
    final json = await _client.get('/rewards');
    return RewardsSummary.fromJson(json as Map<String, dynamic>);
  }
}
