import 'package:gen/gen.dart';
import 'package:hipocapp/product/service/interface/content_operarion.dart';
import 'package:hipocapp/product/service/manager/product_service_path.dart';
import 'package:vexana/vexana.dart';

/// Get last entries service
final class ContentService extends ContentOperarion {
  ContentService(INetworkManager<EmptyModel> networkManager) : _networkManager = networkManager;

  final INetworkManager<EmptyModel> _networkManager;
  @override
  Future<List<ContentModel>?> getContentList(String contentType) async {
    final response = await _networkManager.send<ContentResponseModel, ContentResponseModel>(
      ProductServicePath.content.value + contentType,
      parseModel: ContentResponseModel(),
      method: RequestType.GET,
    );

    // Null tells the page that the request failed; an empty list means there is nothing to show.
    if (response.error != null) return null;
    return response.data?.contentModel ?? [];
  }
}
