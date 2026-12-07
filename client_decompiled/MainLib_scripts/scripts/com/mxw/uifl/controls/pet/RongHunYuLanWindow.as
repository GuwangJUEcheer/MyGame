package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.roles.avatar.PetSprite;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.uifl.base.controls.MWindow;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class RongHunYuLanWindow extends MWindow
   {
      
      private var _petMovie:PetSprite;
      
      private var _petBg:Sprite;
      
      private var _curSkin:int = -1;
      
      public function RongHunYuLanWindow()
      {
         super();
         this.mouseEnabled = false;
         this.initWindowUI();
      }
      
      private function initWindowUI() : void
      {
         closeBtn = new MWindowCloseBtnF();
         background = new MWindow_background();
         titleBackground = new MPane_background();
         titleTextField = new TextField();
         background.width = 400;
         background.height = 360;
         this.addChild(background);
         this.addChild(titleBackground);
         this.addChild(titleTextField);
         this.addChild(closeBtn);
         title = "尾兽真实效果预览";
         super.drawWindowLayout();
         this._petBg = new PetPic_background();
         this._petBg.width = 376;
         this._petBg.height = 280;
         this._petBg.x = 12;
         this._petBg.y = 64;
         addChild(this._petBg);
         this._petBg.mouseEnabled = this._petBg.mouseChildren = false;
      }
      
      public function setPetSkin(param1:int) : void
      {
         this._curSkin = param1;
         this.removePetMovie();
         if(param1 <= 0)
         {
            return;
         }
         this._petMovie = new PetSprite(this);
         this._petMovie.skin = param1;
         this._petMovie.setAction(ActionPet.stand0);
         this._petMovie.render();
         this._petMovie.play();
         this._petMovie.mouseEnabled = this._petMovie.mouseChildren = false;
         this._petMovie.x = 200;
         this._petMovie.y = 315;
         var _loc2_:int = this.getChildIndex(this._petBg);
         addChildAt(this._petMovie,_loc2_ + 1);
         API.customHander.addTick(this._petMovie);
      }
      
      private function removePetMovie() : void
      {
         if(this._petMovie)
         {
            if(this._petMovie.parent)
            {
               this.removeChild(this._petMovie);
            }
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.destroy();
         super.onCloseBtnClick(param1);
      }
      
      public function destroy() : void
      {
         this.removePetMovie();
         this._curSkin = -1;
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
   }
}

