// Backend URL for Sahha profile registration service.
// For Android emulator use 10.0.2.2 to reach the host machine. Change to
// a deployed URL for devices or production builds.
const String sahhaBackendBase = 'http://10.0.2.2:3000';

// Sahha sandbox account token (only for quick local testing).
// Paste ONLY the token part here (without the leading 'account ' prefix).
// WARNING: Do NOT commit production account tokens. Prefer server-side
// registration flow for production.
// NOTE: This project previously used a placeholder; replace with a fresh
// account token obtained from Sahha (see README or use the account token
// command). Example token (sandbox/testing):
const String sahhaAccountToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJodHRwczovL2FwaS5zYWhoYS5haS9jbGFpbXMvYWNjb3VudElkIjoiMTVkZjA0NzYtNGNhZC00MWJiLWExYzAtMTE3Mzg0ZGFlNGJlIiwiaHR0cHM6Ly9hcGkuc2FoaGEuYWkvY2xhaW1zL2FkbWluIjoiVHJ1ZSIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9hY2NvdW50IjoiVHJ1ZSIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9zYWhoYUFwaVNjb3BlIjoic2FuZGJveCIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9yZWdpb24iOiJVUyIsImV4cCI6MTc3NDI1OTIyOCwiaXNzIjoiaHR0cHM6Ly9zYWhoYS1wcm9kdWN0aW9uLmF1LmF1dGgwLmNvbS8iLCJhdWQiOiJodHRwczovL3NhaGhhLXByb2R1Y3Rpb24uYXUuYXV0aDAuY29tL2FwaS92Mi8ifQ.i_s5hU478kOEt6WtFBU_sOBnan53Ow47cAYtUJs9nq8';
