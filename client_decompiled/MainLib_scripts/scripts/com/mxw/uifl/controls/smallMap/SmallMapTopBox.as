package com.mxw.uifl.controls.smallMap
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.AS2LinkButton;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class SmallMapTopBox extends Sprite
   {
      
      public var download:AS2LinkButton;
      
      public var shoucang:MButton3;
      
      public var chongzhi:AS2LinkButton;
      
      public var luntan:AS2LinkButton;
      
      public var guanwang:AS2LinkButton;
      
      public function SmallMapTopBox()
      {
         super();
         this.createButtons();
      }
      
      public function onClickChongzhi() : void
      {
         Config.gotoAs2CZ();
      }
      
      private function createButtons() : void
      {
         this.download = this.getButton(LangUtil.get("COMMON_DOWNLOAD"),Config.DownloadUrl + "?url=" + Config.FavUrl + "&name=火影世界",null);
         this.shoucang = new SmallMapWindow_MTabButton2F();
         this.shoucang.textColor = 16777215;
         this.shoucang.text = LangUtil.get("COLLECTION");
         this.shoucang.width = 40;
         addChild(this.shoucang);
         this.shoucang.addEventListener(MouseEvent.CLICK,this.onClickShoucang,false,0,true);
         this.guanwang = this.getButton(LangUtil.get("AVEYOND"),Config.HomePageUrl,null);
         this.luntan = this.getButton(LangUtil.get("FORUM"),Config.BBSUrl,null);
         this.download.visible = Config.enableDownload;
         this.download.filters = [StyleUtil.getHueFilter(-38)];
         this.shoucang.visible = !Config.hideFavMenu();
         this.updateDisplayList();
      }
      
      private function updateDisplayList() : void
      {
         var _loc4_:MButton3 = null;
         var _loc1_:Array = [this.luntan,this.guanwang,this.shoucang,this.download,this.chongzhi];
         var _loc2_:* = int(_loc1_.length);
         var _loc3_:* = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _loc1_[_loc3_];
            if((Boolean(_loc4_)) && _loc4_.visible)
            {
               _loc4_.x = -(_loc3_ + 1) * _loc4_.width;
            }
            else
            {
               _loc1_.splice(_loc3_,1);
               _loc2_--;
               _loc3_--;
            }
            _loc3_++;
         }
      }
      
      public function createCzButton() : void
      {
         this.chongzhi = this.getButton(LangUtil.get("CASH_SHOP_PAY"),Config.getCzUrl(),this.onClickChongzhi);
         this.chongzhi.visible = Config.ENABLE_CZ == "1" ? true : false;
         this.updateDisplayList();
      }
      
      private function getButton(param1:String, param2:String, param3:Function) : AS2LinkButton
      {
         var _loc4_:AS2LinkButton = new AS2LinkButton(param2);
         var _loc5_:DisplayObject = new SmallMapWindow_MTabButton2_upSkin();
         _loc5_.width = 40;
         _loc4_.setSkins(_loc5_,null);
         _loc4_.textColor = 16777215;
         _loc4_.text = param1;
         _loc4_.clickFun = param3;
         addChild(_loc4_);
         return _loc4_;
      }
      
      private function onClickShoucang(param1:MouseEvent) : void
      {
         Config.addFav();
      }
   }
}

