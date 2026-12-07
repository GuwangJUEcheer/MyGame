package com.mxw.uifl.chat
{
   import com.mxw.common.API;
   import com.mxw.common.ui.chat.TextWithFace;
   import com.mxw.data.chat.ChatTextInfo;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class FriendChat extends Sprite
   {
      
      private static const WIDTH:int = 216;
      
      private var title:TextField;
      
      private var _msgData:ChatTextInfo;
      
      private var text:TextWithFace;
      
      public function FriendChat(param1:ChatTextInfo)
      {
         super();
         this._msgData = param1;
         this.title = new TextField();
         this.title.width = WIDTH;
         this.title.height = 20;
         this.addChild(this.title);
         if(param1.charIdFrom == API.dataCenter.stats.id)
         {
            this.title.textColor = 42306;
         }
         else
         {
            this.title.textColor = 26367;
         }
         this.title.text = this.getName() + " " + this.fomatTime(param1.date.getHours()) + ":" + this.fomatTime(param1.date.getMinutes()) + ":" + this.fomatTime(param1.date.getSeconds());
         this.text = new TextWithFace();
         this.text.setWidth(WIDTH);
         this.text.setColor("#ffffff");
         this.text.setText(param1.text);
         this.addChild(this.text);
         this.text.y = this.title.height;
      }
      
      private function getName() : String
      {
         if(this._msgData.charIdFrom == API.dataCenter.stats.id)
         {
            return API.dataCenter.stats.name;
         }
         return this._msgData.chatInfo ? this._msgData.chatInfo.name : "";
      }
      
      private function fomatTime(param1:int) : String
      {
         if(param1 < 10)
         {
            return "0" + param1.toString();
         }
         return param1.toString();
      }
   }
}

