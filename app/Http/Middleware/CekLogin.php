<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class CekLogin
{
    public function handle(Request $request, Closure $next): Response
    {
        if (!session()->has('iduser')) {
            return redirect()->route('login')->with('err', 'Silakan login dulu');
        }
        return $next($request);
    }
}
