# API 명세서

# 공통
- Base URL : /api
- 데이터 형식 : JSON
- 인증 구현방식 : JWT
- 시간 형식 : 2026-12-08T00:00:00

# 1. 인증 (auth)


# 회원가입 API

[POST] /api/auth/signup
// Request Body

{
  "email": "user@example.com",
  "password": "password1234",
  "name": "홍길동",
  "phone": "010-1234-5678"
}

// Response Body
{
    "code": "success",
  "message": "회원가입이 완료되었습니다.",
  "data": {
    "userId": 1,
    "email": "user@example.com",
    "name": "홍길동",
    "role": "USER"
  }
}

# 로그인 API

[POST] /api/auth/login
// Request Body

{
  "email": "user@example.com",
  "password": "password1234!"
}

// Respone Body
{
  "code": "success",
  "message": "로그인에 성공했습니다.",
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiJ9...",
    "refreshToken": "eyJhbGciOiJIUzI1NiJ9..."
  }
}

# 로그아웃 API 

[POST] /api/suth/logout
// Request Body

{

  "code": "success",
  "message": "로그아웃되었습니다.",
  "data": null
}

# 토큰 재발급 API

[POST] /api/auth/refresh
// Request Body

{
  "refreshToken": "eyJhbGciOiJIUzI1NiJ9..."
}

//Response Body
{
  "code": "success",
  "message": "토큰이 재발급되었습니다.",
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiJ9..."
  }
}


# 2. 자원 (resources)

# 자원 전체 목록조회

[GET] /api/resources?type=ROOM&category=LARGE
//Response Body

{
  "code": "success",
  "message": "자원 목록 조회에 성공했습니다.",
  "data": [
    {
      "resourceId": 1,
      "name": "대회의실 A",
      "type": "ROOM",
      "category": "LARGE",
      "stockCount": 6,
      "location": "3층",
      "isActive": true
    },
    {
      "resourceId": 7,
      "name": "노트북",
      "type": "EQUIPMENT",
      "category": "LAPTOP",
      "stockCount": 10,
      "location": "총무팀 보관함",
      "isActive": true
    }
  ]
}

# 자원 상세조회

[GET] /api/resources/{resourceId}

{
  "code": "success",
  "message": "자원 조회에 성공했습니다.",
  "data": {
    "resourceId": 1,
    "name": "대회의실 A",
    "type": "ROOM",
    "category": "LARGE",
    "capacity": 6,
    "stockCount": 1,
    "location": "3층",
    "isActive": true
  }
}

# 관리자의 자원등록

[POST] /api/resources
// Request Body

{
  "name": "빔프로젝터",
  "type": "EQUIPMENT",
  "category": "PROJECTOR",
  "stockCount": 3,
  "location": "총무팀 보관함"
}

// Response Body
{
  "code": "success",
  "message": "자원이 등록되었습니다.",
  "data": {
    "resourceId": 21,
    "name": "빔프로젝터",
    "type": "EQUIPMENT",
    "category": "PROJECTOR",
    "stockCount": 3,
    "isActive": true
  }
}

# 관리자의 자원 수정

[PUT] /api/resources/{resourceId}
//Request Body

{
  "name": "빔프로젝터",
  "category": "PROJECTOR",
  "stockCount": 4,
  "location": "1층 장비실",
  "isActive": true
}

//Response Body
{
  "code": "success",
  "message": "자원이 수정되었습니다.",
  "data": {
    "resourceId": 25,
    "name": "빔프로젝터",
    "stockCount": 4,
    "location": "2층 장비실",
    "isActive": true
  }
}

# 관리자의 자원삭제

[DELETE] /api/resources/{resourceId}
//Response Body 

// isActive=false (비활성화)
{
  "code": "success",
  "message": "자원이 비활성화되었습니다.",
  "data": null
}


# 3. 예약


# 예약 생성

[POST] /api/reservations
//Request Body

{
  "resourceId": 11,
  "startTime": "2026-12-10T10:00:00",
  "endTime": "2026-12-10T11:00:00",
  "quantity": 2,
  "purpose": "외부 미팅"
}

//Response Body
{
  "code": "success",
  "message": "예약이 완료되었습니다.",
  "data": {
    "reservationId": 12,
    "userId": 1,
    "resourceId": 7,
    "resourceName": "노트북",
    "startTime": "2026-12-10T10:00:00",
    "endTime": "2026-12-10T11:00:00",
    "quantity": 2,
    "purpose": "외부 미팅",
    "status": "CONFIRMED",
    "createdAt": "2026-12-08T14:30:00"
  }
}

# 내 예약 목록조회

[GET] /api/reservations/me?status=CONFIRMED
//Response Body
{
  "code": "success",
  "message": "내 예약 목록 조회에 성공했습니다.",
  "data": [
    {
      "reservationId": 12,
      "resourceId": 7,
      "resourceName": "노트북",
      "startTime": "2026-12-10T10:00:00",
      "endTime": "2026-12-10T11:00:00",
      "quantity": 2,
      "status": "CONFIRMED"
    }
  ]
}

# 예약 상세조회

[GET] /api/reservations/{reservationId}
//Response Body

{
  "code": "success",
  "message": "예약 조회에 성공했습니다.",
  "data": {
    "reservationId": 12,
    "userId": 1,
    "userName": "홍길동",
    "resourceId": 7,
    "resourceName": "노트북",
    "startTime": "2026-12-10T10:00:00",
    "endTime": "2026-12-10T11:00:00",
    "quantity": 2,
    "purpose": "외부 미팅",
    "status": "CONFIRMED",
    "createdAt": "2026-12-08T14:30:00"
  }
}

# 예약취소
[PATCH] /api/reservations/{reservationId}/cancel
//Response Body

{
  "code": "success",
  "message": "예약이 취소되었습니다.",
  "data": {
    "reservationId": 12,
    "status": "CANCELED"
  }
}

# 관리자의 전체 예약조회
// Response Body

{
  "code": "success",
  "message": "전체 예약 조회에 성공했습니다.",
  "data": [
    {
      "reservationId": 12,
      "userName": "홍길동",
      "resourceName": "노트북",
      "startTime": "2026-12-10T10:00:00",
      "endTime": "2026-12-10T11:00:00",
      "quantity": 2,
      "status": "CONFIRMED"
    }
  ]
}


# HTTP 상태 코드
400 : 잘못된 요청 
401 : 요청 거부 (인증)
403 : 권한 부족
404 : 요청한 문서 찾지 못함
409 : 서버의 상태와 요청이 충돌됨
