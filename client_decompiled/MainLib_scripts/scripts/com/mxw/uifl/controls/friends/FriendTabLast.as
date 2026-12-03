package com.mxw.uifl.controls.friends
{
   import com.mxw.common.API;
   import flash.display.Sprite;
   
   public class FriendTabLast extends Sprite
   {
      
      private var _listGird:FriendGird;
      
      public function FriendTabLast()
      {
         super();
         this.init();
      }
      
      public function update() : void
      {
         this._listGird.setData(API.dataCenter.friendListData.lastLinkArr);
      }
      
      private function init() : void
      {
         this._listGird = new FriendGird(FriendWindow2.TYPE_LASTLINK);
         this.addChild(this._listGird);
      }
   }
}

