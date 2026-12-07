package com.mxw.uifl.controls.marry
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.display.DisplayObject;
   import flash.geom.Point;
   
   public class MarryJuBanWindow extends UIWindow
   {
      
      private var hmMarry:MarryJuBanCell;
      
      private var ptMarry:MarryJuBanCell;
      
      private var smMarryBg:DisplayObject;
      
      private var smTexArea:TextArea2;
      
      private var fgMaryy:MarryJuBanCell;
      
      public function MarryJuBanWindow()
      {
         super(350,515,true);
         title = LangUtil.get("MARRY_JUBAN_TITLE");
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:Point = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc1_ = new Point();
         _loc1_.x = _contentBg.x + UIConfig.CONTENT_GAP;
         _loc1_.y = _contentBg.y + UIConfig.CONTENT_GAP + 15;
         _loc2_ = _contentBg.width - 2 * UIConfig.CONTENT_GAP;
         _loc3_ = 80;
         _contentBg.height += 60;
         this.ptMarry = new MarryJuBanCell(MarryTableManager.MARRY_PUTONG);
         this.ptMarry.title = LangUtil.get("MARRY_JUBAN_PUTONG");
         this.ptMarry.setSize(_loc2_,_loc3_);
         this.ptMarry.contentTxt = LangUtil.get("MARRY_JUBAN_PUTONG_DESC");
         this.ptMarry.x = _loc1_.x;
         this.ptMarry.y = _loc1_.y;
         this.ptMarry.btnVisible = !MarryTableManager.getInstance().isMaryyHelp;
         addChild(this.ptMarry);
         _loc1_.y += _loc3_ + 17;
         _loc3_ = 100;
         this.fgMaryy = new MarryJuBanCell(MarryTableManager.MARRY_FUGUI,UIConfig.UI_BLUE);
         this.fgMaryy.title = LangUtil.get("MARRY_JUBAN_FUGUI");
         this.fgMaryy.setSize(_loc2_,_loc3_);
         this.fgMaryy.contentTxt = LangUtil.get("MARRY_JUBAN_FUGUI_DESC");
         this.fgMaryy.x = _loc1_.x;
         this.fgMaryy.y = _loc1_.y;
         this.fgMaryy.btnVisible = !MarryTableManager.getInstance().isMaryyHelp;
         addChild(this.fgMaryy);
         _loc1_.y += _loc3_ + 17;
         _loc3_ = 100;
         this.hmMarry = new MarryJuBanCell(MarryTableManager.MARRY_HAOMEN,UIConfig.UI_PINK);
         this.hmMarry.title = LangUtil.get("MARRY_JUBAN_HAOMEN");
         this.hmMarry.setSize(_loc2_,_loc3_);
         this.hmMarry.contentTxt = LangUtil.get("MARRY_JUBAN_HAOHUA_DESC");
         this.hmMarry.x = _loc1_.x;
         this.hmMarry.y = _loc1_.y;
         this.hmMarry.btnVisible = !MarryTableManager.getInstance().isMaryyHelp;
         addChild(this.hmMarry);
         _loc1_.y += _loc3_;
         _loc3_ = 128;
         this.smMarryBg = new MPane_background();
         this.smMarryBg.x = _loc1_.x;
         this.smMarryBg.y = _loc1_.y;
         this.smMarryBg.width = _loc2_;
         this.smMarryBg.height = _loc3_;
         addChild(this.smMarryBg);
         _loc1_.x += UIConfig.CONTENT_GAP;
         _loc2_ -= UIConfig.CONTENT_GAP + 4;
         this.smTexArea = new TextArea2();
         this.smTexArea.adjustContent = false;
         this.smTexArea.hasGlow = true;
         this.smTexArea.paddingH = 0;
         this.smTexArea.leading = 2;
         this.smTexArea.setPosition(_loc1_.x,_loc1_.y + UIConfig.BORDER_GAP);
         this.smTexArea.setSize(_loc2_,_loc3_);
         this.smTexArea.htmlText = LangUtil.get("MARRY_JUBAN_SHUOMING_DESC");
         addChild(this.smTexArea);
      }
      
      override protected function drawWindowLayout() : void
      {
         background.width = _width;
         background.height = _height;
         super.drawWindowLayout();
         if(_contentBg)
         {
            _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
            _contentBg.height = _height - 45;
         }
      }
   }
}

