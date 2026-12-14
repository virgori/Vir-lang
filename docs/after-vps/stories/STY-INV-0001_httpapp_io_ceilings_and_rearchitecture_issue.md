---
id: "STY-INV-0001"
domain: "INV"
tier: "T1"
category: "architecture"
status: "ONGOING"
date: "2026-11-27"
title: "Soi trần I/O của HttpApp từ bài toán -O3 & iching-vir, mở INV-ISS-0011 tái kiến trúc"
parent: null
children: []
vps_refs:
  - "INV-ISS-0011"
  - "INV-ISS-0008"
  - "INV-ISS-0009"
  - "INV-ISS-0010"
tags:
  - "intervir"
  - "httpapp"
  - "reactor"
  - "keep-alive"
  - "multi-worker"
---

# STY-INV-0001 — Soi trần I/O của `HttpApp` từ bài toán `-O3` & `iching-vir`, mở `INV-ISS-0011`

## 1. Tóm tắt một dòng
Bắt đầu từ câu hỏi đánh giá tiềm năng hiệu năng của `intervir` khi `virc` đạt `-O3` và so sánh `iching-vir` với bản Python, cuộc kiểm toán hot path phơi bày rằng **kiến trúc I/O hiện tại của `HttpApp` — chứ không phải codegen `-O3` — mới là nút thắt lớn nhất**, dẫn tới việc mở ngay `INV-ISS-0011`.

## 2. Bối cảnh
- `iching-vir` đang chạy production trên lớp framework cấp cao `HttpApp` của `intervir`.
- Trước đó `INV-ISS-0008` đã vá sự cố 504 do idle TCP client chặn accept loop bằng `http/clients.vri`, nhưng giữ nguyên mô hình thực thi đồng bộ một luồng.
- Trong cùng repo `intervir`, tầng CLI gateway (`cmd/server.vri`) đã có sẵn `platform/reactor.vri` (`kqueue`/`epoll`) và `SO_REUSEPORT` multi-worker, tạo ra sự phân tách kiến trúc giữa gateway và `HttpApp`.

## 3. Các trần kiến trúc soi ra ở commit `c16021c`
1. **Không có Keep-Alive:** `dispatchHttpClient` đóng socket cứng sau mỗi request và mọi response helper trong `http/context.vri` hardcode `Connection: close`.
2. **Listener-only poll 10 ms + quét tuyến tính `MSG_PEEK` + parse 2 lần:** `inspectClient` peek và `parse_into` trước, sau đó `dispatch_client` đọc và `parse_into` lần hai vào một `req_buf` 10 MB dùng chung.
3. **Single-worker đồng bộ:** Dưới tải đồng thời cao có truy vấn PostgreSQL/SQLite chậm, một handler chậm trên `iching-vir` có thể gây head-of-line blocking toàn tiến trình.
4. **Ghi response rời rạc & rò state toàn cục:** Mỗi response phát 2–3 `send` syscalls, `try_serve` cấp phát trọn kích thước file, và metadata theo từng request (`req_raw_buf`, `req_header_len`, `requestByteLength`) bị ghi vào `app_state` dùng chung.

## 4. Hành động đã chốt
- Mở chính thức **`INV-ISS-0011`** (*Re-architect HttpApp runtime for event-driven reactor, keep-alive, and multi-worker concurrency*, `S2`/`P1`, liên kết hai chiều với `INV-ISS-0008`, `INV-ISS-0009`, `INV-ISS-0010`) để đưa `HttpApp` lên `kqueue`/`epoll` một lượt đọc/parse, HTTP/1.1 Keep-Alive, coalesced writes và multi-worker concurrency.

## 5. Bài học rút ra
- Tối ưu compiler (`-O3`) chỉ chuyển hóa trọn vẹn thành throughput web khi trần I/O và concurrency ở tầng runtime được tháo bỏ song hành.
