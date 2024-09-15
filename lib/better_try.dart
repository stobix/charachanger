A tryRunning<A>(A Function() f, {required A Function() orElse}){
  try{
    return f();
  } catch (e) {
    return orElse();
  }
}