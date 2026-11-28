from rest_framework import serializers
from apps.notifications.models import Notification
from apps.notifications.services.defaults import public_notification_message


class NotificationSerializer(serializers.ModelSerializer):
    message = serializers.SerializerMethodField()

    def get_message(self, obj):
        return public_notification_message(obj.type, obj.message)

    class Meta:
        model  = Notification
        fields = [
            'id', 'type', 'title', 'message', 'reference_id', 'event_key',
            'is_read', 'created_at',
        ]
        read_only_fields = [
            'id', 'type', 'title', 'message', 'reference_id', 'event_key',
            'created_at',
        ]
