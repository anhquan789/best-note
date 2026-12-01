class AttachmentPolicy {
  const AttachmentPolicy({this.maxBytes = 25 * 1024 * 1024, this.blockedExtensions = defaultBlockedExtensions});
  final int maxBytes;
  final Set<String> blockedExtensions;
  AttachmentCheck validate({required String name, required int sizeBytes}) => throw UnimplementedError();
}

const defaultBlockedExtensions = <String>{};

sealed class AttachmentCheck {
  const AttachmentCheck();
}

class AttachmentOk extends AttachmentCheck {
  const AttachmentOk(this.safeName);
  final String safeName;
}

class AttachmentRejected extends AttachmentCheck {
  const AttachmentRejected(this.reason);
  final AttachmentProblem reason;
}

enum AttachmentProblem { empty, tooLarge, blockedType }

String attachmentMessage(AttachmentProblem p, {int maxBytes = 25 * 1024 * 1024}) => throw UnimplementedError();
String sanitizeFileName(String name) => throw UnimplementedError();
String uniqueFileName(String name, Iterable<String> existing) => throw UnimplementedError();
