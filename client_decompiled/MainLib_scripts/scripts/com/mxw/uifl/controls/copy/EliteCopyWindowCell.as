package com.mxw.uifl.controls.copy
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseLoading;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.text.TextFormatAlign;
   
   public class EliteCopyWindowCell extends BailianCell
   {
      
      private var _enterLabel:MLabel;
      
      public function EliteCopyWindowCell()
      {
         super();
         this.newLabel();
      }
      
      private function newLabel() : void
      {
         this._enterLabel = BaseUtil.getLabel("");
         this._enterLabel.adjustContent = false;
         this._enterLabel.align = TextFormatAlign.CENTER;
         this._enterLabel.width = this.width;
         this._enterLabel.height = 20;
         this._enterLabel.x = 0;
         this._enterLabel.y = 100;
         addChild(this._enterLabel);
      }
      
      override public function get height() : Number
      {
         return 124;
      }
      
      override protected function startSetData() : void
      {
         var _loc1_:int = 0;
         var _loc2_:PortraitHead = null;
         BaseLoading.hideLoading(this);
         if(!isLock)
         {
            _loc1_ = int(data.bossId);
            if(StringTool.getMobString(_loc1_).indexOf("【BOSS】") == -1)
            {
               _name.text = StringTool.getMobString(_loc1_);
            }
            else
            {
               _name.text = StringTool.getMobString(_loc1_).substring(6);
            }
            btnTf.text = CN.replaceString(CN.CHAPTER,_level);
            this._enterLabel.text = CN.replaceString(LangUtil.get("ELITE_COPY_CELL_COUNT"),data.count,data.maxEnter);
            _loc2_ = new PortraitHead(true,-1,-1,PortraitHead.TYPE_MONSTER);
            _loc2_.skin = _loc1_;
            _loc2_.x = 84 >> 1;
            _loc2_.y = (81 >> 1) - 4;
            itemIcon.addChild(_loc2_);
            background.visible = _name.visible = btnTf.visible = itemIcon.visible = !isLock;
         }
      }
      
      override public function get width() : Number
      {
         return 84;
      }
      
      override public function setValue(param1:Object, param2:int, param3:int = -1) : void
      {
         removeData();
         data = param1;
         _level = param2;
         _copyId = param3;
         if(_isComplete)
         {
            this.startSetData();
         }
      }
   }
}

