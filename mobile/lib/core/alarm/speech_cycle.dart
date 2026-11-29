// Nhịp "chuông - đọc tên lịch" lúc báo thức kêu. Chuông do máy hạ tiếng theo
// lịch đặt sẵn, lời đọc do app hẹn giờ, nên hai bên phải lấy chung số ở đây.

/// Chuông kêu một mình chừng này rồi máy mới đọc.
const speakDelay = Duration(seconds: 3);

/// Đọc lại sau mỗi khoảng này.
const speakEvery = Duration(seconds: 10);

/// Đọc trong 5 phút. Sau đó chuông kêu to liên tục.
const speakTimes = 30;

// Chừa chỗ cho tên lịch dài mà mỗi nhịp vẫn còn đoạn chuông to để đánh thức
const _quietFor = Duration(seconds: 5);
const _fade = Duration(milliseconds: 200);
const _riseAgain = Duration(milliseconds: 500);
// Lỡ nhịp ít hơn chừng này thì đoạn chuông nhỏ vẫn còn đủ để đọc
const _late = Duration(seconds: 1);

/// Một mốc âm lượng: [ducked] là lúc chuông nhỏ lại.
typedef RingStep = ({Duration at, bool ducked});

/// Chờ [first] rồi đọc, tổng cộng [times] lần cách nhau [speakEvery].
typedef SpeechPlan = ({Duration first, int times});

List<RingStep> ringSteps() => [
  (at: Duration.zero, ducked: false),
  for (var i = 0; i < speakTimes; i++) ..._beat(speakDelay + speakEvery * i),
];

List<RingStep> _beat(Duration start) => [
  (at: start - _fade, ducked: false),
  (at: start, ducked: true),
  (at: start + _quietFor, ducked: true),
  (at: start + _quietFor + _riseAgain, ducked: false),
];

/// [sinceRing] là thời gian từ lúc chuông bắt đầu tới lúc màn báo thức mở.
SpeechPlan speechPlan(Duration sinceRing) {
  if (sinceRing.isNegative || sinceRing >= speakEvery * speakTimes) {
    return (first: speakDelay, times: 1);
  }
  var beat = 0;
  while (speakDelay + speakEvery * beat + _late < sinceRing) {
    beat++;
  }
  if (beat >= speakTimes) return (first: speakDelay, times: 1);
  final wait = speakDelay + speakEvery * beat - sinceRing;
  return (
    first: wait.isNegative ? Duration.zero : wait,
    times: speakTimes - beat,
  );
}
