class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    // Handle different backend response formats
    bool success = json['success'] ?? true; // Default to true if not present
    String message = json['message'] ?? json['Message'] ?? '';
    
    // If message contains "successful" or "OTP sent", treat as success
    if (message.toLowerCase().contains('successful') || 
        message.toLowerCase().contains('otp sent')) {
      success = true;
    }
    
    return ApiResponse<T>(
      success: success,
      message: message,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'message': message,
        'data': data,
      };
}
