import '../../domain/models/community_post_model.dart';
import '../../domain/repositories/community_repository.dart';

class MockCommunityRepositoryImpl implements CommunityRepository {
  static final List<CommunityPost> _posts = [
    CommunityPost(
      id: 'p1',
      authorName: 'BS. Trần Văn A',
      authorRole: 'Bác sĩ chuyên khoa Tim mạch',
      time: '2 giờ trước',
      tag: 'Chia sẻ',
      title: 'Những thói quen tốt để có một trái tim khỏe mạnh',
      content:
          'Tập thể dục đều đặn 30 phút mỗi ngày, duy trì chế độ ăn giảm muối, hạn chế mỡ động vật và giảm stress là ba yếu tố quan trọng nhất để giữ cho hệ tim mạch luôn khỏe mạnh. Đặc biệt, người cao tuổi cần chú ý đo huyết áp định kỳ hàng tuần.',
      likes: 24,
      isLiked: false,
      comments: [
        'Cảm ơn chia sẻ rất hữu ích của bác sĩ!',
        'Bác sĩ cho em hỏi nếu huyết áp lúc nghỉ là 135/85 thì có cần uống thuốc chưa ạ?',
        'Bài viết viết rất dễ hiểu.',
      ],
    ),
    CommunityPost(
      id: 'p2',
      authorName: 'Nguyễn Minh Tâm',
      authorRole: 'Thành viên',
      time: '4 giờ trước',
      tag: 'Hỏi đáp',
      title: 'Cách giảm đau đầu tự nhiên tại nhà hiệu quả?',
      content:
          'Dạo gần đây tôi thường bị đau nửa đầu vào buổi chiều muộn khi làm việc với máy tính nhiều. Có cách nào massage, châm cứu hay phương pháp tự nhiên nào giảm đau nhanh chóng mà không cần dùng đến paracetamol không mọi người?',
      likes: 5,
      isLiked: false,
      comments: [
        'Bạn thử uống nhiều nước ấm và massage nhẹ vùng thái dương xem sao.',
        'Nên đứng dậy đi lại sau mỗi 45 phút làm việc nhé, có thể do mỏi vai gáy gây đau đầu.',
      ],
    ),
    CommunityPost(
      id: 'p3',
      authorName: 'BS. Lê Thị Mai',
      authorRole: 'Bác sĩ Dinh dưỡng',
      time: '1 ngày trước',
      tag: 'Chia sẻ',
      title: 'Bổ sung Vitamin D đúng cách cho trẻ sơ sinh và trẻ nhỏ',
      content:
          'Vitamin D rất quan trọng cho sự phát triển xương của trẻ. Liều lượng khuyến nghị hàng ngày là 400 IU cho trẻ bú mẹ hoàn toàn. Nên bổ sung vào buổi sáng để trẻ hấp thu tốt nhất cùng sữa. Tránh tự ý tăng liều khi chưa có chỉ định.',
      likes: 42,
      isLiked: true,
      comments: [
        'Con em 3 tháng tuổi đang dùng liều 400 IU mỗi ngày ạ.',
        'Rất chi tiết và khoa học bác sĩ ơi.',
      ],
    ),
    CommunityPost(
      id: 'p4',
      authorName: 'Trần Hoàng Long',
      authorRole: 'Thành viên',
      time: '2 ngày trước',
      tag: 'Hỏi đáp',
      title: 'Chỉ số đường huyết lúc đói là 6.2 mmol/L có nguy hiểm không?',
      content:
          'Tôi vừa đi xét nghiệm máu định kỳ về, kết quả Glucose là 6.2. Tôi có tìm hiểu thì mức này nằm ở giai đoạn tiền tiểu đường. Xin hỏi tôi có cần kiêng khem tinh bột hay đồ ngọt tuyệt đối không?',
      likes: 12,
      isLiked: false,
      comments: [
        'Tiền tiểu đường thì chủ yếu thay đổi lối sống, hạn chế đồ ngọt và tập thể thao là chỉ số sẽ đẹp lại thôi bạn ơi.',
        'Bạn nên đi khám bác sĩ nội tiết để được tư vấn chế độ dinh dưỡng cụ thể nhé.',
      ],
    ),
    CommunityPost(
      id: 'p5',
      authorName: 'Phạm Thanh Thảo',
      authorRole: 'Thành viên',
      time: '3 ngày trước',
      tag: 'Chia sẻ',
      title: 'Kinh nghiệm tự theo dõi huyết áp tại nhà cho người cao tuổi',
      content:
          'Bố mình bị cao huyết áp nhiều năm nay. Kinh nghiệm của mình là nên đo huyết áp vào cùng một khung giờ cố định (thường là sáng sớm sau khi ngủ dậy) và ghi chép lại vào sổ hoặc ứng dụng. Đo ở tư thế ngồi nghỉ ngơi thoải mái ít nhất 5 phút trước khi đo.',
      likes: 18,
      isLiked: false,
      comments: [
        'Đo huyết áp tại nhà giúp bác sĩ điều chỉnh liều thuốc chính xác hơn nhiều đấy bạn.',
        'Nhà mình cũng áp dụng đo sáng tối hằng ngày cho ông.',
      ],
    ),
  ];

  @override
  Future<List<CommunityPost>> getPosts() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_posts);
  }

  @override
  Future<void> addPost(CommunityPost post) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _posts.insert(0, post);
  }

  @override
  Future<void> updatePost(CommunityPost post) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _posts.indexWhere((p) => p.id == post.id);
    if (idx != -1) {
      _posts[idx] = post;
    }
  }

  @override
  Future<void> deletePost(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _posts.removeWhere((p) => p.id == id);
  }

  @override
  Future<void> addComment(String postId, String comment) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx != -1) {
      final post = _posts[idx];
      final updatedComments = List<String>.from(post.comments)..add(comment);
      _posts[idx] = post.copyWith(comments: updatedComments);
    }
  }

  @override
  Future<void> toggleLike(String postId) async {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx != -1) {
      final post = _posts[idx];
      final newLiked = !post.isLiked;
      final newLikes = newLiked ? post.likes + 1 : post.likes - 1;
      _posts[idx] = post.copyWith(isLiked: newLiked, likes: newLikes);
    }
  }
}
