package com.mxw.uifl.controls.friends
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.TextArea2;
   import flash.display.Sprite;
   import flash.text.TextFormat;
   
   public class ChouRenTab extends Sprite
   {
      
      private var _listGird:FriendGird;
      
      private var _textArea:TextArea2;
      
      public function ChouRenTab()
      {
         super();
         this.init();
      }
      
      public function update() : void
      {
         this._listGird.setData(API.dataCenter.friendListData.chouRenArr);
      }
      
      private function init() : void
      {
         this._listGird = new FriendGird(FriendWindow2.TYPE_CHOU_REN);
         this.addChild(this._listGird);
         this._textArea = new TextArea2();
         this._textArea.paddingV = 0;
         this._textArea.hasGlow = true;
         this._textArea.setSize(width,32);
         this._textArea.y = this._listGird.y + this._listGird.height + 4;
         var _loc1_:TextFormat = this._textArea.textFormat;
         _loc1_.align = "center";
         this._textArea.textFormat = _loc1_;
         this._textArea.htmlText = CN.CHOURENTAB_SAY;
         addChild(this._textArea);
      }
   }
}

