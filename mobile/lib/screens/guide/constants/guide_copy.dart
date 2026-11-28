// Chữ của ba trang hướng dẫn. Đoạn giữa hai dấu ** được in đậm. Mỗi câu phải
// đúng với app: đổi hành vi thì sửa chữ ở đây.
typedef GuideText = ({String title, List<String> points});

const listGuide = (
  title: 'Màn lịch của bạn',
  points: [
    '**Ô lớn** là việc gần nhất. Việc **một lần** làm xong thì bấm '
        '“Đánh dấu đã xong”.',
    'Các việc sau xếp theo giờ. **Chạm vào một việc** để sửa hoặc xóa.',
    'Không tiện nói thì bấm **ô dấu cộng** ngay trên nút nói để tự nhập.',
  ],
);

const voiceGuide = (
  title: 'Nói rồi chốt lịch',
  points: [
    'Bấm **Nhấn để nói** rồi nói như nói chuyện. Nhớ nói rõ **sáng hay '
        'chiều**.',
    '**Xem lại giờ** trên hộp. Chỉ khi bạn bấm lưu thì lịch mới được tạo.',
    'Cũng nói được: “dời họp sang 4 giờ chiều”, “xóa lịch đi ăn”, “mai tui '
        'có lịch gì”.',
  ],
);

const alarmGuide = (
  title: 'Khi tới giờ',
  points: [
    'Bấm **Xong** khi đã làm, hoặc **Hoãn 10 phút** để được nhắc lại.',
    'Muốn đổi tiếng chuông thì vào **Cài đặt → Chuông báo thức**, chọn '
        'chuông có sẵn trên máy.',
    'Nên bấm **Thử kêu sau 10 giây** một lần để chắc máy kêu được.',
  ],
);

const styleCardTitle = 'Bạn chỉnh được kiểu báo';
const styleCardNote =
    'Đổi lúc nào cũng được tại **Cài đặt → Kiểu báo**. Chỉ rung thì máy '
    'không phát chuông, không đọc to.';

const guidePageCount = 3;
