import os

from django.contrib.auth import get_user_model
from django.contrib.auth.models import Group
from django.core.management.base import BaseCommand

User = get_user_model()


class Command(BaseCommand):
    help = "Cria grupos padrão, aloca usuários e gera superusuário e contas de exemplo de forma idempotente."

    def _garantir_grupo(self, usuario, grupo, label_usuario):
        if not usuario.groups.filter(pk=grupo.pk).exists():
            usuario.groups.add(grupo)
            self.stdout.write(
                self.style.SUCCESS(f"Usuário '{label_usuario}' adicionado ao grupo '{grupo.name}'.")
            )

    def handle(self, *args, **options):
        grupo_tecnico, _ = Group.objects.get_or_create(name="TECNICO")
        grupo_comum, _ = Group.objects.get_or_create(name="USUARIO_COMUM")

        # 1. Superusuário
        admin_username = os.getenv("DJANGO_SUPERUSER_USERNAME", "admin")
        admin_email = os.getenv("DJANGO_SUPERUSER_EMAIL", "admin@pydesk.local")
        admin_password = os.getenv("DJANGO_SUPERUSER_PASSWORD", "Admin@123456")

        admin_user = User.objects.filter(username=admin_username).first()
        if admin_user is None:
            admin_user = User.objects.create_superuser(
                username=admin_username,
                email=admin_email,
                password=admin_password,
            )
            self.stdout.write(self.style.SUCCESS(f"Superusuário '{admin_username}' criado."))
        else:
            self.stdout.write(f"Superusuário '{admin_username}' já existe; mantido.")

        # 2. Usuário técnico de exemplo -> grupo TECNICO
        tec_username = os.getenv("DEMO_TECNICO_USERNAME", "tecnico")
        tec_email = os.getenv("DEMO_TECNICO_EMAIL", "tecnico@pydesk.local")
        tec_password = os.getenv("DEMO_TECNICO_PASSWORD", "Tecnico@123456")

        tecnico, created = User.objects.get_or_create(
            username=tec_username,
            defaults={
                "email": tec_email,
                "first_name": "Técnico",
                "last_name": "Suporte",
            },
        )
        if created:
            tecnico.set_password(tec_password)
            tecnico.save()
            self.stdout.write(self.style.SUCCESS(f"Usuário técnico '{tec_username}' criado."))
        else:
            self.stdout.write(f"Usuário técnico '{tec_username}' já existe; mantido.")
        self._garantir_grupo(tecnico, grupo_tecnico, tec_username)

        # 3. Usuário comum de exemplo -> grupo USUARIO_COMUM
        comum_username = os.getenv("DEMO_USUARIO_USERNAME", "usuario")
        comum_email = os.getenv("DEMO_USUARIO_EMAIL", "usuario@pydesk.local")
        comum_password = os.getenv("DEMO_USUARIO_PASSWORD", "Usuario@123456")

        usuario, created = User.objects.get_or_create(
            username=comum_username,
            defaults={
                "email": comum_email,
                "first_name": "Usuário",
                "last_name": "Comum",
            },
        )
        if created:
            usuario.set_password(comum_password)
            usuario.save()
            self.stdout.write(self.style.SUCCESS(f"Usuário comum '{comum_username}' criado."))
        else:
            self.stdout.write(f"Usuário comum '{comum_username}' já existe; mantido.")
        self._garantir_grupo(usuario, grupo_comum, comum_username)