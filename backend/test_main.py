import os
import unittest
from unittest.mock import Mock, patch

from fastapi import HTTPException

from main import TranslationRequest, translate


class TranslationTests(unittest.TestCase):
    def test_sends_tamil_text_to_azure_and_returns_english(self):
        response = Mock()
        response.json.return_value = [{"translations": [{"text": " Hello " }]}]
        with (
            patch.dict(
                os.environ,
                {
                    "AZURE_TRANSLATOR_KEY": "test-key",
                    "AZURE_TRANSLATOR_REGION": "test-region",
                },
                clear=True,
            ),
            patch("main.requests.post", return_value=response) as post,
        ):
            result = translate(TranslationRequest(text="வணக்கம்"))

        self.assertEqual(result.translation, "Hello")
        post.assert_called_once()
        args, kwargs = post.call_args
        self.assertEqual(
            args[0], "https://api.cognitive.microsofttranslator.com/translate"
        )
        self.assertEqual(
            kwargs["params"], {"api-version": "3.0", "from": "ta", "to": "en"}
        )
        self.assertEqual(kwargs["json"], [{"Text": "வணக்கம்"}])
        self.assertEqual(
            kwargs["headers"]["Ocp-Apim-Subscription-Region"], "test-region"
        )

    def test_requires_azure_credentials(self):
        with patch.dict(os.environ, {}, clear=True):
            with self.assertRaises(HTTPException) as raised:
                translate(TranslationRequest(text="வணக்கம்"))

        self.assertEqual(raised.exception.status_code, 503)


if __name__ == "__main__":
    unittest.main()
