package com.mxw.uifl.controls.prize
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.events.CharactorEvent;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class PrizeCheckInCell extends Sprite
   {
      
      public static const CHECKED:int = 1;
      
      public static const CANCHECK:int = 2;
      
      public static const CANNOTCHECK:int = 3;
      
      private var getBtn:MButton3;
      
      private var cells:Array = [];
      
      private var _index:int;
      
      public var line:Sprite;
      
      private var checkedImg:MovieClip;
      
      public function PrizeCheckInCell(param1:int)
      {
         super();
         this._index = param1;
         this.initView();
      }
      
      public function setData() : void
      {
         var _loc2_:Array = null;
         var _loc3_:ItemData = null;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:PrizeItemCell = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Gift,"everyday");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,["day" + this._index]);
         if(_loc1_)
         {
            _loc2_ = [];
            _loc4_ = 0;
            for each(_loc5_ in _loc1_)
            {
               _loc4_++;
            }
            _loc6_ = 1;
            while(_loc6_ <= _loc4_)
            {
               _loc3_ = ItemFactory.createSingleItem(int(_loc1_["item" + _loc6_].itemId));
               _loc3_.count = int(_loc1_["item" + _loc6_].count);
               _loc3_.canTrade = false;
               _loc2_.push(_loc3_);
               _loc6_++;
            }
            _loc8_ = 60;
            _loc9_ = int(_loc2_.length);
            _loc10_ = 1;
            while(_loc10_ <= _loc9_)
            {
               _loc7_ = new PrizeItemCell();
               _loc7_.x = _loc8_ + (_loc7_.width + 5) * _loc10_;
               _loc7_.y = 2;
               _loc7_.setCellValue(_loc2_[_loc10_ - 1]);
               addChild(_loc7_);
               _loc7_.setPic();
               this.cells.push(_loc7_);
               _loc10_++;
            }
         }
      }
      
      public function showIconFlyAnimation() : void
      {
         var _loc1_:PrizeItemCell = null;
         var _loc2_:Point = null;
         var _loc3_:MovieClip = null;
         for each(_loc1_ in this.cells)
         {
            if(_loc1_.icon)
            {
               _loc2_ = new Point(0,0);
               _loc2_ = _loc1_.icon.localToGlobal(_loc2_);
               _loc3_ = BaseUtil.getMCCopy(_loc1_.icon);
               _loc3_.x = _loc2_.x;
               _loc3_.y = _loc2_.y;
               API.ui.content.showItemFlyAnimation(_loc3_);
            }
         }
      }
      
      private function initView() : void
      {
         this.line = new LineHPicF();
         this.line.width = 439;
         addChild(this.line);
         var _loc1_:MGlowLabel = new MGlowLabel();
         _loc1_.color = UIConfig.UI_ORANGE;
         _loc1_.text = CN.replaceString(LangUtil.get("PRIZE_CELL_LABEL"),this._index);
         _loc1_.width = UIConfig.btn_width_four;
         _loc1_.setPosition(10,15);
         addChild(_loc1_);
         this.getBtn = new MButtonF();
         addChild(this.getBtn);
         this.getBtn.x = width - 50;
         this.getBtn.y = 10;
         this.getBtn.text = LangUtil.get("PRIZE_QIANDAO");
         this.getBtn.addEventListener(MouseEvent.CLICK,this.__getGift,false,0,true);
         this.checkedImg = new UISwfMovieClipAgent("UISwf_CheckIn_CheckedImg",true).mcIgnoreLoading;
         addChild(this.checkedImg);
         this.checkedImg.x = this.getBtn.x;
         this.checkedImg.y = this.getBtn.y - 8;
         this.checkedImg.visible = false;
         this.setData();
      }
      
      public function setStatus(param1:int) : void
      {
         switch(param1)
         {
            case CHECKED:
               this.getBtn.visible = false;
               this.checkedImg.visible = true;
               break;
            case CANCHECK:
               this.getBtn.text = LangUtil.get("PRIZE_QIANDAOlINGJIANG");
               this.getBtn.enabled = this.getBtn.visible = true;
               this.checkedImg.visible = false;
               break;
            case CANNOTCHECK:
               this.getBtn.visible = true;
               this.getBtn.enabled = false;
               this.checkedImg.visible = false;
         }
      }
      
      private function __getGift(param1:MouseEvent) : void
      {
         if(API.dataCenter.isPackgeFull())
         {
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
            return;
         }
         var _loc2_:CharactorEvent = new CharactorEvent(CharactorEvent.SIGN_IN);
         EventManager.dispatchEvent(_loc2_);
      }
   }
}

