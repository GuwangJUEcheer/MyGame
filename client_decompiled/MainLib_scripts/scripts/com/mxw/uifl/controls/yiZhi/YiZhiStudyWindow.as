package com.mxw.uifl.controls.yiZhi
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.spirit.SpiritColor;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import gs.TweenLite;
   
   public class YiZhiStudyWindow extends UIWindow
   {
      
      private var _tempNpcStatus:Array;
      
      public var teacherPanel:TeacherPanel;
      
      private var _yuanBaoLabel:MLabel;
      
      private var _yuanbaoEnable:Boolean;
      
      private var _tempCellDatas:Array;
      
      private var _freeCnt:int;
      
      private var _housePanel:Sprite;
      
      public var yiZhiContainer:YiZhiContainer;
      
      private var _jinBiLabel:MLabel;
      
      public function YiZhiStudyWindow()
      {
         super(772,564,false);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.teacherPanel)
         {
            this.teacherPanel.destroy();
         }
         if(this.yiZhiContainer)
         {
            this.yiZhiContainer.removeAllCells();
         }
         super.onCloseBtnClick(param1);
      }
      
      private function onSkinReady(param1:Event) : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:DisplayObject = null;
         var _loc4_:DisplayObject = null;
         var _loc5_:DisplayObject = null;
         if(param1)
         {
            ProgressView.hideProgress(this);
         }
         this._housePanel = new Sprite();
         this._housePanel.x = _contentBg.x + 2;
         this._housePanel.y = _contentBg.y + 2;
         addChild(this._housePanel);
         _loc2_ = new UISwfMovieClipAgent("UISwf_yizhi_background",true).mcIgnoreLoading;
         this._housePanel.addChild(_loc2_);
         _loc3_ = new UISwfMovieClipAgent("UISwf_yizhi_titleSkin",true).mcIgnoreLoading;
         _loc3_.width = 190;
         _loc3_.x = UIConfig.BORDER_GAP;
         _loc3_.y = UIConfig.BORDER_GAP;
         this._housePanel.addChild(_loc3_);
         _loc4_ = new MIconGoldYuanBaoF();
         _loc4_.x = _loc3_.x + UIConfig.BORDER_GAP;
         _loc4_.y = _loc3_.y + 5;
         this._housePanel.addChild(_loc4_);
         this._yuanBaoLabel = BaseUtil.getLabel("0",UIConfig.UI_YELLOW);
         this._yuanBaoLabel.x = _loc4_.x + _loc4_.width;
         this._yuanBaoLabel.y = _loc4_.y - 2;
         this._housePanel.addChild(this._yuanBaoLabel);
         _loc5_ = new UISwfMovieClipAgent("UISwf_yizhi_yuli",true).mcIgnoreLoading;
         _loc5_.x = this._yuanBaoLabel.x + 70;
         _loc5_.y = _loc4_.y + 2;
         this._housePanel.addChild(_loc5_);
         MToolTipText.createToolTip(API.stage,_loc5_,LangUtil.get("YIZHI_YUELI_ICON_TIP"));
         this._jinBiLabel = BaseUtil.getLabel("0");
         this._jinBiLabel.x = _loc5_.x + _loc5_.width;
         this._jinBiLabel.y = this._yuanBaoLabel.y;
         this._housePanel.addChild(this._jinBiLabel);
         this.yiZhiContainer = new YiZhiContainer();
         this.yiZhiContainer.x = _loc3_.x;
         this.yiZhiContainer.y = _loc3_.y + _loc3_.height + 30;
         this._housePanel.addChild(this.yiZhiContainer);
         this.teacherPanel = new TeacherPanel();
         this.teacherPanel.x = 31;
         this.teacherPanel.y = _loc2_.height - 100;
         this._housePanel.addChild(this.teacherPanel);
         this.updateNpcStatus(this._tempNpcStatus,this._freeCnt,this._yuanbaoEnable);
         this.setYiZhiData(this._tempCellDatas);
         this.updateYueLiAndYuanBao();
      }
      
      override protected function onDatReady() : void
      {
      }
      
      public function playPickYiZhiEffect(param1:Array) : void
      {
         var _loc5_:YiZhiData = null;
         var _loc6_:ByteArrayImage = null;
         var _loc7_:Point = null;
         if(!this.teacherPanel)
         {
            return;
         }
         var _loc2_:int = param1 ? int(param1.length) : 0;
         var _loc3_:Point = new Point();
         _loc3_.x = this.teacherPanel.x + this.teacherPanel.packBtn.x;
         _loc3_.y = this.teacherPanel.y + this.teacherPanel.packBtn.y;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = YiZhiData.getYiZhiData(param1[_loc4_].itemid);
            _loc6_ = new ByteArrayImage();
            _loc6_.data = _loc5_.iconInfo;
            _loc7_ = this.yiZhiContainer.getYiZhiPoint(param1[_loc4_].pos);
            _loc6_.x = this.yiZhiContainer.x + _loc7_.x + 10;
            _loc6_.y = this.yiZhiContainer.y + _loc7_.y + 10;
            this._housePanel.addChild(_loc6_);
            TweenLite.to(_loc6_,2,{
               "x":_loc3_.x,
               "y":_loc3_.y,
               "onComplete":this.onEffectEnd,
               "onCompleteParams":[_loc6_]
            });
            _loc4_++;
         }
      }
      
      public function setYiZhiData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:YiZhiData = null;
         this._tempCellDatas = param1;
         if(this.yiZhiContainer)
         {
            this.yiZhiContainer.setData(param1);
            if(Boolean(param1) && param1.length > 0)
            {
               this.teacherPanel.sellAllBtn.enabled = true;
               this.teacherPanel.pickAllBtn.enabled = false;
               _loc2_ = 0;
               while(_loc2_ < param1.length)
               {
                  _loc3_ = YiZhiData.getYiZhiData(param1[_loc2_]);
                  if(_loc3_.color != SpiritColor.GRAY)
                  {
                     this.teacherPanel.pickAllBtn.enabled = true;
                     break;
                  }
                  _loc2_++;
               }
            }
            else
            {
               this.teacherPanel.pickAllBtn.enabled = this.teacherPanel.sellAllBtn.enabled = false;
            }
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("YIZHI_STUDY_WINDOW_TITLE");
         _contentBg = new MYellow_background();
         _contentBg.y = 38;
         _contentBg.x = UIConfig.CONTENT_GAP;
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - UIConfig.CONTENT_GAP - _contentBg.y;
         addChild(_contentBg);
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_yizhi_background",true);
         if(_loc1_.content)
         {
            this.onSkinReady(null);
         }
         else
         {
            ProgressView.showProgress(this);
            _loc1_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onSkinReady);
         }
      }
      
      public function updateNpcStatus(param1:Array, param2:int, param3:Boolean) : void
      {
         this._tempNpcStatus = param1;
         this._freeCnt = param2;
         this._yuanbaoEnable = param3;
         if(this.teacherPanel)
         {
            this.teacherPanel.updateNpcStatus(param1,param2,param3);
            this.updateYueLiAndYuanBao();
         }
      }
      
      private function onEffectEnd(param1:DisplayObject) : void
      {
         if(Boolean(param1) && Boolean(param1.parent))
         {
            this._housePanel.removeChild(param1);
         }
      }
      
      public function updateYueLiAndYuanBao() : void
      {
         this._yuanBaoLabel.text = API.dataCenter.cashMoney + "";
         this._jinBiLabel.text = YiZhiManager.getInstance().yueLi + "";
      }
   }
}

