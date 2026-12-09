import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';

export function middleware(request: NextRequest) {
  // Matikan sementara logika di sini agar tidak looping
  return NextResponse.next();
}

export const config = {
  matcher: [],
};