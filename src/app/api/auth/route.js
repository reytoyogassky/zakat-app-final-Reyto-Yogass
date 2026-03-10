import { NextResponse } from 'next/server'

export async function POST(request) {
  const { key } = await request.json()
  const secret = process.env.APP_SECRET_KEY
  if (!secret) {
    return NextResponse.json({ error: 'Server tidak dikonfigurasi' }, { status: 500 })
  }
  if (key !== secret) {
    return NextResponse.json({ error: 'Kode rahasia salah' }, { status: 401 })
  }
  const res = NextResponse.json({ ok: true })
  res.cookies.set('amilin_token', secret, {
    httpOnly: true,
    sameSite: 'lax',
    maxAge: 60 * 60 * 24 * 30, // 30 hari
    path: '/',
  })
  return res
}

export async function DELETE() {
  const res = NextResponse.json({ ok: true })
  res.cookies.delete('amilin_token')
  return res
}
