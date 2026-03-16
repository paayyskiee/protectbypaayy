#!/bin/bash

PANEL="/var/www/pterodactyl"

echo "================================="
echo "PTERODACTYL ADMIN RESTRICT"
echo "================================="

if [ "$EUID" -ne 0 ]; then
echo "Run as root"
exit
fi

cd $PANEL

echo "Membuat middleware pembatas admin..."

cat <<EOF > app/Http/Middleware/AdminRestrict.php
<?php

namespace Pterodactyl\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class AdminRestrict
{
    public function handle(Request \$request, Closure \$next)
    {
        \$user = auth()->user();

        if (\$user && \$user->root_admin && \$user->id != 1) {

            \$blocked = [
                'admin.nodes',
                'admin.locations',
                'admin.nests',
                'admin.settings',
                'admin.api',
            ];

            foreach (\$blocked as \$route) {
                if (str_starts_with(\$request->route()->getName(), \$route)) {
                    abort(403);
                }
            }
        }

        return \$next(\$request);
    }
}
EOF

echo "Register middleware..."

sed -i "/protected \$middlewareGroups = \[/a \ \ \ \ 'admin.restrict' => \App\Http\Middleware\AdminRestrict::class," app/Http/Kernel.php

echo "Clear cache panel..."

php artisan config:clear
php artisan cache:clear
php artisan route:clear
php artisan view:clear

echo "Selesai."
