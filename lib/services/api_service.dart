import '../core/api_client.dart';
import '../models/application.dart';
import '../models/contract.dart';
import '../models/experience.dart';
import '../models/forum.dart';
import '../models/job_type.dart';
import '../models/news_item.dart';
import '../models/offer.dart';
import '../models/payment.dart';
import '../models/user.dart';
import '../models/video.dart';

/// Fachada sobre el API de Ocupa2. Un método por endpoint del Swagger.
class ApiService {
  final ApiClient _c;
  ApiService(this._c);

  /// Convierte una respuesta en lista de mapas, tolerando distintas envolturas
  /// (`[...]`, `{ items: [...] }`, `{ offers: [...] }`, etc.).
  List<Map<String, dynamic>> _asList(dynamic data) {
    if (data is List) {
      return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    if (data is Map) {
      for (final key in ['items', 'results', 'data', 'offers', 'list', 'rows']) {
        if (data[key] is List) {
          return (data[key] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
    }
    return const [];
  }

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};

  // ----------------------- Auth -----------------------

  /// Devuelve { token, user }.
  Future<({String token, User user})> register({
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String referralMatricula,
  }) async {
    final data = await _c.post('/auth/register', data: {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'password': password,
      'referralMatricula': referralMatricula,
    });
    final m = _asMap(data);
    return (token: m['token'].toString(), user: User.fromJson(_asMap(m['user'])));
  }

  Future<({String token, User user})> login({
    required String email,
    required String password,
  }) async {
    final data = await _c.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    final m = _asMap(data);
    return (token: m['token'].toString(), user: User.fromJson(_asMap(m['user'])));
  }

  Future<void> forgotPassword({
    required String email,
    required String referralMatricula,
  }) async {
    await _c.post('/auth/forgot-password', data: {
      'email': email,
      'referralMatricula': referralMatricula,
    });
  }

  // ----------------------- Perfil -----------------------

  Future<User> me() async => User.fromJson(_asMap(await _c.get('/me')));

  Future<User> updateProfile({
    required String firstName,
    required String lastName,
    required String cedula,
    required String gender,
    required String birthDate, // yyyy-MM-dd
  }) async {
    final data = await _c.put('/me/profile', data: {
      'firstName': firstName,
      'lastName': lastName,
      'cedula': cedula,
      'gender': gender,
      'birthDate': birthDate,
    });
    // Algunos backends devuelven el usuario en `data` o en `data.user`.
    final m = _asMap(data);
    return User.fromJson(m['user'] is Map ? _asMap(m['user']) : m);
  }

  Future<void> changePassword(String password) async {
    await _c.put('/me/password', data: {'password': password});
  }

  /// Sube una imagen en base64 (o data URI) y devuelve su URL pública.
  Future<String> uploadImage(String base64OrDataUri, {String? filename}) async {
    final data = await _c.post('/uploads', data: {
      'image': base64OrDataUri,
      if (filename != null) 'filename': filename,
    });
    return _asMap(data)['url'].toString();
  }

  // ----------------------- Catálogo -----------------------

  Future<List<JobType>> jobTypes() async =>
      _asList(await _c.get('/job-types')).map(JobType.fromJson).toList();

  // ----------------------- Experiencias -----------------------

  Future<List<Experience>> myExperiences() async =>
      _asList(await _c.get('/me/experiences')).map(Experience.fromJson).toList();

  Future<Experience> addExperience({
    required String title,
    required String description,
    String? jobTypeKey,
    String? certificateImage,
  }) async {
    final data = await _c.post('/me/experiences', data: {
      'title': title,
      'description': description,
      if (jobTypeKey != null) 'jobTypeKey': jobTypeKey,
      if (certificateImage != null) 'certificateImage': certificateImage,
    });
    return Experience.fromJson(_asMap(data));
  }

  Future<void> deleteExperience(String id) async =>
      _c.delete('/me/experiences/$id');

  // ----------------------- Pagos -----------------------

  /// Cobro simulado (1 USD). Devuelve el id del pago aprobado.
  Future<String> pay({
    required String cardNumber,
    required String cvv,
    required int expMonth,
    required int expYear,
    String? cardholder,
  }) async {
    final data = await _c.post('/payments', data: {
      'cardNumber': cardNumber,
      'cvv': cvv,
      'expMonth': expMonth,
      'expYear': expYear,
      if (cardholder != null) 'cardholder': cardholder,
    });
    final m = _asMap(data);
    return (m['id'] ?? m['paymentId']).toString();
  }

  Future<List<Payment>> myPayments() async =>
      _asList(await _c.get('/me/payments')).map(Payment.fromJson).toList();

  // ----------------------- Ofertas -----------------------

  Future<List<Offer>> offers({String? jobTypeKey, String? contractType}) async {
    final data = await _c.get('/offers', query: {
      if (jobTypeKey != null) 'jobTypeKey': jobTypeKey,
      if (contractType != null) 'contractType': contractType,
    });
    return _asList(data).map(Offer.fromJson).toList();
  }

  Future<Offer> offer(String id) async =>
      Offer.fromJson(_asMap(await _c.get('/offers/$id')));

  Future<List<Offer>> myOffers() async =>
      _asList(await _c.get('/me/offers')).map(Offer.fromJson).toList();

  Future<Offer> createOffer(Map<String, dynamic> body) async =>
      Offer.fromJson(_asMap(await _c.post('/offers', data: body)));

  Future<void> deactivateOffer(String id) async =>
      _c.post('/offers/$id/deactivate');

  // ----------------------- Aplicaciones -----------------------

  Future<Application> apply(
    String offerId, {
    required String comment,
    List<Map<String, dynamic>> answers = const [],
  }) async {
    final data = await _c.post('/offers/$offerId/apply', data: {
      'comment': comment,
      if (answers.isNotEmpty) 'answers': answers,
    });
    return Application.fromJson(_asMap(data));
  }

  Future<List<Application>> offerApplications(String offerId) async =>
      _asList(await _c.get('/offers/$offerId/applications'))
          .map(Application.fromJson)
          .toList();

  Future<List<Application>> myApplications() async =>
      _asList(await _c.get('/me/applications')).map(Application.fromJson).toList();

  /// Calificar / descartar / finalista / ganador. Al poner status=winner el
  /// backend crea un contrato automáticamente.
  Future<Application> updateApplication(
    String id, {
    int? rating,
    String? status,
    num? salary,
    String? currency,
    String? startDate,
    String? duration,
  }) async {
    final data = await _c.patch('/applications/$id', data: {
      if (rating != null) 'rating': rating,
      if (status != null) 'status': status,
      if (salary != null) 'salary': salary,
      if (currency != null) 'currency': currency,
      if (startDate != null) 'startDate': startDate,
      if (duration != null) 'duration': duration,
    });
    return Application.fromJson(_asMap(data));
  }

  // ----------------------- Me gusta -----------------------

  Future<({bool liked, int likesCount})> like(String offerId) async {
    final m = _asMap(await _c.post('/offers/$offerId/like'));
    return (liked: m['liked'] == true, likesCount: (m['likesCount'] ?? 0) as int);
  }

  Future<({bool liked, int likesCount})> unlike(String offerId) async {
    final m = _asMap(await _c.delete('/offers/$offerId/like'));
    return (liked: m['liked'] == true, likesCount: (m['likesCount'] ?? 0) as int);
  }

  Future<List<Offer>> myLikes() async =>
      _asList(await _c.get('/me/likes')).map(Offer.fromJson).toList();

  // ----------------------- Foro -----------------------

  Future<List<ForumTopic>> forumTopics() async =>
      _asList(await _c.get('/forum/topics')).map(ForumTopic.fromJson).toList();

  Future<ForumTopic> forumTopic(String id) async =>
      ForumTopic.fromJson(_asMap(await _c.get('/forum/topics/$id')));

  Future<ForumTopic> createTopic({
    required String title,
    required String description,
  }) async {
    final data = await _c.post('/forum/topics', data: {
      'title': title,
      'description': description,
    });
    return ForumTopic.fromJson(_asMap(data));
  }

  Future<void> addTopicComment(String topicId, String body) async =>
      _c.post('/forum/topics/$topicId/comments', data: {'body': body});

  // ----------------------- Contratos -----------------------

  Future<List<Contract>> myContracts({String? status}) async {
    final data = await _c.get('/me/contracts', query: {
      if (status != null) 'status': status,
    });
    return _asList(data).map(Contract.fromJson).toList();
  }

  Future<Contract> contract(String id) async =>
      Contract.fromJson(_asMap(await _c.get('/contracts/$id')));

  Future<void> setContractTerms(
    String id, {
    required num salary,
    String currency = 'DOP',
    required String startDate,
    required String duration,
  }) async {
    await _c.put('/contracts/$id/terms', data: {
      'salary': salary,
      'currency': currency,
      'startDate': startDate,
      'duration': duration,
    });
  }

  Future<void> acceptContract(String id) async => _c.post('/contracts/$id/accept');
  Future<void> rejectContract(String id) async => _c.post('/contracts/$id/reject');

  Future<void> addContractComment(String id, String body) async =>
      _c.post('/contracts/$id/comments', data: {'body': body});

  Future<void> addContractPhoto(String id, String photo, String description) async =>
      _c.post('/contracts/$id/photos', data: {'photo': photo, 'description': description});

  Future<void> cancelContract(String id, String justification) async =>
      _c.post('/contracts/$id/cancel', data: {'justification': justification});

  // ----------------------- Noticias / Videos -----------------------

  Future<List<NewsItem>> news({int limit = 12}) async =>
      _asList(await _c.get('/news', query: {'limit': limit})).map(NewsItem.fromJson).toList();

  Future<List<Video>> videos() async =>
      _asList(await _c.get('/videos')).map(Video.fromJson).toList();
}
