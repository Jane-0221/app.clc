import 'dart:async';

Stream<R> combineLatest2<A, B, R>(
  Stream<A> streamA,
  Stream<B> streamB,
  R Function(A valueA, B valueB) combine,
) {
  late StreamController<R> controller;
  StreamSubscription<A>? subscriptionA;
  StreamSubscription<B>? subscriptionB;
  A? latestA;
  B? latestB;
  var hasA = false;
  var hasB = false;

  void emit() {
    if (hasA && hasB) {
      controller.add(combine(latestA as A, latestB as B));
    }
  }

  controller = StreamController<R>(
    onListen: () {
      subscriptionA = streamA.listen((value) {
        latestA = value;
        hasA = true;
        emit();
      }, onError: controller.addError);
      subscriptionB = streamB.listen((value) {
        latestB = value;
        hasB = true;
        emit();
      }, onError: controller.addError);
    },
    onPause: () {
      subscriptionA?.pause();
      subscriptionB?.pause();
    },
    onResume: () {
      subscriptionA?.resume();
      subscriptionB?.resume();
    },
    onCancel: () async {
      await subscriptionA?.cancel();
      await subscriptionB?.cancel();
    },
  );

  return controller.stream;
}

Stream<R> combineLatest3<A, B, C, R>(
  Stream<A> streamA,
  Stream<B> streamB,
  Stream<C> streamC,
  R Function(A valueA, B valueB, C valueC) combine,
) {
  late StreamController<R> controller;
  StreamSubscription<A>? subscriptionA;
  StreamSubscription<B>? subscriptionB;
  StreamSubscription<C>? subscriptionC;
  A? latestA;
  B? latestB;
  C? latestC;
  var hasA = false;
  var hasB = false;
  var hasC = false;

  void emit() {
    if (hasA && hasB && hasC) {
      controller.add(combine(latestA as A, latestB as B, latestC as C));
    }
  }

  controller = StreamController<R>(
    onListen: () {
      subscriptionA = streamA.listen((value) {
        latestA = value;
        hasA = true;
        emit();
      }, onError: controller.addError);
      subscriptionB = streamB.listen((value) {
        latestB = value;
        hasB = true;
        emit();
      }, onError: controller.addError);
      subscriptionC = streamC.listen((value) {
        latestC = value;
        hasC = true;
        emit();
      }, onError: controller.addError);
    },
    onPause: () {
      subscriptionA?.pause();
      subscriptionB?.pause();
      subscriptionC?.pause();
    },
    onResume: () {
      subscriptionA?.resume();
      subscriptionB?.resume();
      subscriptionC?.resume();
    },
    onCancel: () async {
      await subscriptionA?.cancel();
      await subscriptionB?.cancel();
      await subscriptionC?.cancel();
    },
  );

  return controller.stream;
}
