@extends('layouts.app')

@section('title', 'Beranda - ' + appName)

@section('content')
    @if (typeof success !== 'undefined' && success)
        <div style="background:#dcfce7; border:1px solid #86efac; color:#166534; padding:12px 14px; border-radius:8px; margin-bottom:16px;">
            {{ success }}
        </div>
    @endif

    @if (typeof errorMessage !== 'undefined' && errorMessage)
        <div style="background:#fee2e2; border:1px solid #fca5a5; color:#991b1b; padding:12px 14px; border-radius:8px; margin-bottom:16px;">
            {{ errorMessage }}
        </div>
    @endif

    <h1>Hello World</h1>
@endsection
