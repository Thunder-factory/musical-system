from django.urls import path

from apps.assistant.views import AssistantChatView, AssistantTranscribeView

urlpatterns = [
    path('chat/', AssistantChatView.as_view(), name='assistant-chat'),
    path('transcribe/', AssistantTranscribeView.as_view(), name='assistant-transcribe'),
]
