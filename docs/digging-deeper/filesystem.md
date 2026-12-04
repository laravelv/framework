---
title: Filesystem
description: Laravel V guide to Filesystem.
---

# Filesystem

Local-disk storage with traversal protection, plus an S3-compatible driver that shares the same surface.

## Local Driver

```v
mut fs := laravel.new_filesystem('storage/app')

fs.put('notes/hi.txt', 'hello')!
fs.get('notes/hi.txt')!        // 'hello'
fs.exists('notes/hi.txt')      // true
fs.size('notes/hi.txt')!       // 5
fs.delete('notes/hi.txt')
```

> [!WARNING]
> Names containing `..` are rejected with `filesystem: path traversal denied`. Empty names are rejected too.

## S3-Compatible Driver

```v
mut s3 := laravel.new_s3_filesystem(laravel.S3Config{
    endpoint: 'https://s3.example.com'
    bucket:   'assets'
    key:      'KEY'
    secret:   'SECRET'
}, 'storage/s3mirror')

s3.put('logo.png', bytes)!
s3.get('logo.png')!
s3.exists('logo.png')
s3.delete('logo.png')
```

In this release the S3 driver persists under `local_root/bucket/name` so tests run offline; swap the backend for HTTP calls to a real endpoint when deploying. The method surface (`put/get/exists/delete`) stays identical.

Next: [Mail](mail.md) · [Sessions](sessions.md)
